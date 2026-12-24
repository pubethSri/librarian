// Windows Script Host (JScript), not Node: runs a PowerShell script without showing a
// window and passes its exit code back, so Task Scheduler still sees failures.
// (-WindowStyle Hidden alone flashes a terminal; conhost --headless always returns 0.)
//   wscript.exe //B //Nologo //E:jscript run-hidden.js C:\path\to\script.ps1
var script = WScript.Arguments(0);
var command = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + script + '"';
WScript.Quit(new ActiveXObject('WScript.Shell').Run(command, 0, true));
