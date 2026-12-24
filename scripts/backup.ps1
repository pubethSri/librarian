<#
.SYNOPSIS
  Daily backup of the production database (Neon) to temp/backups/prod-<stamp>.dump.

.DESCRIPTION
  Reads DIRECT_DATABASE_URL (Neon's non-pooled URL) from .env.prod, runs pg_dump -Fc
  in a throwaway postgres container (no local Postgres install needed), checks the
  dump is readable (pg_restore --list), keeps the newest 14 and logs to backup.log.
  If Docker Desktop is closed it logs SKIP and stops (exit 0); it never starts Docker.
  Failed dumps are retried, and a Windows notification shows if the backup still fails. A dump is written as partial-<stamp>.dump and
  only renamed to prod-<stamp>.dump once it has passed the check.
  Scheduled daily by Windows Task Scheduler, through run-hidden.js so no window shows:

    wscript.exe //B //Nologo //E:jscript C:\librarian\scripts\run-hidden.js C:\librarian\scripts\backup.ps1

  Restore into a scratch DB (never over production by accident):
    docker run --rm -v C:/librarian/temp/backups:/b postgres:18-alpine `
      pg_restore --no-owner --no-acl -d "<scratch url>" /b/prod-<stamp>.dump

.PARAMETER Keep
  How many prod-*.dump files to keep (default 14). Empty files don't count.

.PARAMETER EnvFile
  File holding DIRECT_DATABASE_URL (default: .env.prod in the repo root).

.PARAMETER PgImage
  Docker image for pg_dump; its major version must be >= the server's (default postgres:18-alpine, matching Neon).

.PARAMETER BackupDir
  Where dumps and backup.log go (default: temp/backups in the repo root).

.PARAMETER Attempts
  How many times to try the dump (default 3).

.PARAMETER RetrySeconds
  Pause between attempts (default 30).

.PARAMETER DockerWaitSeconds
  How long to wait if Docker Desktop is open but still starting up (default 240). The scheduled task is stopped after 15 minutes,
  so keep this plus all attempts below that.
#>
param(
	[int]$Keep = 14,
	[string]$EnvFile = '',
	[string]$PgImage = 'postgres:18-alpine',
	[string]$BackupDir = '',
	[int]$Attempts = 3,
	[int]$RetrySeconds = 30,
	[int]$DockerWaitSeconds = 240
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $BackupDir) { $BackupDir = Join-Path $root 'temp\backups' }
$log = Join-Path $BackupDir 'backup.log'
$url = $null
New-Item -ItemType Directory -Force $BackupDir | Out-Null

# Strips connection details from anything that gets logged or shown
function Hide-Secrets([string]$text) {
	if ($script:url) {
		$secrets = @($script:url)
		$uri = $script:url -as [uri]
		if ($uri -and $uri.Host) {
			$secrets += $uri.Host, $uri.Host.Split('.')[0]
			$secrets += $uri.UserInfo -split ':', 2
			$secrets += $uri.UserInfo -split ':', 2 | ForEach-Object { [uri]::UnescapeDataString($_) }
		}
		foreach ($secret in ($secrets | Where-Object { $_ } | Sort-Object Length -Descending -Unique)) {
			$text = $text.Replace($secret, '***')
		}
	}
	$text = $text -replace '\w+://\S+', '***'
	$text = $text -replace '(user|role|database|server at|host name|host) "[^"]*"', '$1 "***"'
	return $text -replace '\(\d{1,3}(\.\d{1,3}){3}\)|\([0-9a-fA-F:]*:[0-9a-fA-F:]+\)', '(***)'
}

function Write-Log([string]$message) {
	$line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), (Hide-Secrets $message)
	Add-Content -Path $log -Value $line -Encoding utf8
	Write-Output $line
}

function Read-EnvValue([string]$file, [string]$name) {
	if (-not (Test-Path $file)) { return $null }
	foreach ($line in Get-Content $file) {
		if ($line -match "^\s*$name\s*=\s*(.*)$") {
			return $Matches[1].Trim().Trim('"').Trim("'")
		}
	}
	return $null
}

# Runs docker with a time limit. The database URL goes in through the environment, so it
# never appears on a command line. Returns the exit code and docker's error text.
function Invoke-Docker([string[]]$arguments, [int]$timeoutSeconds) {
	$info = New-Object System.Diagnostics.ProcessStartInfo 'docker'
	$info.Arguments = ($arguments | ForEach-Object {
			if ($_ -match '[\s"]') { '"' + $_.Replace('"', '\"') + '"' } else { $_ }
		}) -join ' '
	$info.UseShellExecute = $false
	$info.CreateNoWindow = $true
	$info.RedirectStandardOutput = $true
	$info.RedirectStandardError = $true
	if ($script:url) { $info.EnvironmentVariables['DIRECT_DATABASE_URL'] = $script:url }

	$process = [System.Diagnostics.Process]::Start($info)
	$stdout = $process.StandardOutput.ReadToEndAsync()
	$stderr = $process.StandardError.ReadToEndAsync()
	if (-not $process.WaitForExit($timeoutSeconds * 1000)) {
		$process.Kill()
		return [pscustomobject]@{ ExitCode = -1; Error = "no answer within $timeoutSeconds seconds" }
	}
	$null = $stdout.Result
	return [pscustomobject]@{ ExitCode = $process.ExitCode; Error = ($stderr.Result -replace '\s+', ' ').Trim() }
}

function Test-Docker { (Invoke-Docker @('version', '--format', '{{.Server.Version}}') 15).ExitCode -eq 0 }

# Docker Desktop is open, but right after sign-in its engine can need a few minutes
function Wait-Docker {
	$deadline = (Get-Date).AddSeconds($DockerWaitSeconds)
	while (-not (Test-Docker)) {
		if ((Get-Date) -ge $deadline) { throw "Docker Desktop is open but was not ready after $DockerWaitSeconds seconds" }
		Start-Sleep -Seconds 5
	}
}

function New-Backup {
	$stamp = Get-Date -Format 'yyyyMMdd-HHmm'
	$partial = Join-Path $BackupDir "partial-$stamp.dump"
	$mount = '{0}:/backups' -f ($BackupDir -replace '\\', '/')
	try {
		# pg_dump writes the file itself: piping binary stdout through PowerShell 5.1 corrupts it
		$dump = 'timeout 120 pg_dump -Fc --no-owner --no-acl -f "/backups/partial-{0}.dump" -d "$DIRECT_DATABASE_URL"' -f $stamp
		$result = Invoke-Docker @('run', '--rm', '-e', 'DIRECT_DATABASE_URL', '-e', 'PGCONNECT_TIMEOUT=20', '-v', $mount, $PgImage, 'sh', '-c', $dump) 150
		if ($result.ExitCode -ne 0) { throw "pg_dump failed (exit $($result.ExitCode)) $($result.Error)" }

		$result = Invoke-Docker @('run', '--rm', '-v', $mount, $PgImage, 'pg_restore', '--list', "/backups/partial-$stamp.dump") 60
		if ($result.ExitCode -ne 0) { throw "the dump is not readable (exit $($result.ExitCode)) $($result.Error)" }

		Rename-Item $partial "prod-$stamp.dump"
		return "prod-$stamp.dump"
	}
	finally {
		if (Test-Path $partial) { Remove-Item $partial }
	}
}

function Show-FailureNotification([string]$message) {
	try {
		$null = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
		$toast = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent('ToastText02')
		$lines = $toast.GetElementsByTagName('text')
		$null = $lines.Item(0).AppendChild($toast.CreateTextNode('Librarian backup failed'))
		$null = $lines.Item(1).AppendChild($toast.CreateTextNode((Hide-Secrets $message)))
		$app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
		[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app).Show($toast)
	}
	catch { Write-Log "WARN  could not show a notification: $($_.Exception.Message)" }
}

try {
	if (-not (Get-Process 'Docker Desktop' -ErrorAction SilentlyContinue)) {
		Write-Log 'SKIP  Docker Desktop is not open'
		exit 0
	}

	if (-not $EnvFile) { $EnvFile = Join-Path $root '.env.prod' }
	$url = Read-EnvValue $EnvFile 'DIRECT_DATABASE_URL'
	if (-not $url) { throw "DIRECT_DATABASE_URL is missing from $EnvFile" }

	# Left behind only if an earlier run was killed halfway
	Get-ChildItem $BackupDir -Filter 'partial-*.dump' |
		Where-Object LastWriteTime -lt (Get-Date).AddDays(-1) |
		Remove-Item

	Wait-Docker

	for ($attempt = 1; ; $attempt++) {
		try { $name = New-Backup; break }
		catch {
			if ($attempt -ge $Attempts) { throw }
			Write-Log "RETRY attempt $attempt of ${Attempts}: $($_.Exception.Message)"
			Start-Sleep -Seconds $RetrySeconds
		}
	}

	$size = (Get-Item (Join-Path $BackupDir $name)).Length
	Write-Log ("OK    {0} ({1:N0} KB)" -f $name, ($size / 1KB))

	# Keep the newest $Keep production dumps (manual local-*.dump files are left alone, empty files don't count)
	Get-ChildItem $BackupDir -Filter 'prod-*.dump' |
		Where-Object Length -gt 0 |
		Sort-Object Name -Descending |
		Select-Object -Skip $Keep |
		ForEach-Object {
			Remove-Item $_.FullName
			Write-Log "PRUNE $($_.Name)"
		}
	exit 0
}
catch {
	Write-Log "FAIL  $($_.Exception.Message)"
	Show-FailureNotification $_.Exception.Message
	exit 1
}
