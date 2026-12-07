# Fair stories — design choices and workflow

Instagram stories made after **มหกรรมหนังสือระดับชาติ 31** (two visits: Fri 23 Oct and Fri 30 Oct 2026), worked out with Claude in sessions on 2026-10-26, 29, 30 and 31. This file records **what was decided and why**, and **how to make them again** for the next fair. Session-by-session notes stay in [`STATUS.md`](STATUS.md) (fair round 2 → ④).

Three stories came out of it:

| Story                       | What it is                                                               | Final file                                                                            |
| --------------------------- | ------------------------------------------------------------------------ | ------------------------------------------------------------------------------------- |
| **Haul**                    | Every cover bought at the fair, as a still (scatter or tidy) and a video | `out/haul/haul-scatter-7-360-r82.png`, `…-r82-anim.mp4`, `haul-tidy-3.png` / `-8.png` |
| **Goods showcase** (Kaguya) | One non-book item shown from every side, photos only                     | `out/kaguya/kaguya-overlap.png`                                                       |
| **Color hunt**              | Nine photos in one color (+ red jokes) for a friend's card site          | `out/hunt/final/1–9.jpg` + dot color `#4C962F`                                        |

Dropped on the way: the **treasure-hunt card** (too much for a first, social fair day), the **fair-moments** story (only one photo — the poster, posted solo), the **stamp-rally** post (told in person) and a separate **goods** story for the acrylic block / rally bookmark (not made this time).

Later stories built with the same tools live here too: the **Frieren exhibition** collage (7 Dec 2026, session the same day) → [section 4](#4-frieren-exhibition-7-dec-2026).

## Where things live

Everything is **untracked** (`temp/` is outside git): photos are personal and large, the scripts are one-off tools.

- **`temp/fair-stories/`** — the photos and results. `README.md` there is the photographer's guide (folders, file names, shooting tips).
  - `covers/` (one per fair book + `_names.txt`, `_tiers.txt`, `_spare/`), `hunt/`, `Kaguya/`, `cover_check/` (lighting tests), `goods/`, `moments/`
  - `out/` — finished stories · `_work/` — crops, graded copies, contact sheets, render pages
- **`temp/story-tools/`** — the scripts (Node + ffmpeg + headless Edge; Python with Pillow — `frieren-pieces.py` also uses numpy):

| Script                                      | Does                                                                                               |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `haul-crop.py`                              | Cover photo → clean, straightened cover                                                            |
| `haul.mjs`                                  | Haul scatter / tidy stills and the haul video                                                      |
| `kaguya.mjs` + `cutout.py`                  | Goods showcase: crops, grade, block / overlap layouts; cut a die-cut sticker out of its background |
| `hunt-grade.mjs` + `pop.py`                 | Color hunt: square crops in four grades                                                            |
| `story.mjs`, `designs.mjs`, `receipts*.mjs` | Earlier mock-up tools (Oct 29); `haul.mjs` replaced `story.mjs haul`                               |
| `grid-prev.py`, `zoom.py`                   | Gridded previews of a folder; a zoomed, gridded view of part of a photo (for reading outlines)     |
| `frieren-pieces.py`                         | Frieren story: cut, snap and grade every piece (photos, comic frames, bubbles, merch) — numpy      |
| `frieren.mjs`                               | Frieren story: overlap layouts, magic-circle page (day / night), title stickers                    |
| `magic-circles.mjs`                         | Six original magic-circle designs → SVG + big transparent PNGs; also imported by `frieren.mjs`     |

Tools needed: **ffmpeg 9** (reads iPhone / iPad **HEIC** natively), **Microsoft Edge** (headless screenshots), Node 24, Python 3 + Pillow (+ numpy for the Frieren cuts), Docker (for the database copy).

## Shared photo treatment

- **One grade for everything** so photos from different nights and lights read as one set: a light denoise (`hqdn3d`) → half-strength auto-levels per photo (evens out white-balance drift) → the same contrast, saturation and warmth → a touch of sharpening. **Web covers** (clean scans) get only the warmth.
- **One fine grain over the finished page**, not per photo, so every cover shares it (in the video it moves frame to frame, like film). Grain also hides old-phone noise; at story size evenness matters more than resolution.
- **Shooting covers at night** (tests in `cover_check/`): stand the book up leaning on a stack, camera level and square to it, 2× or step closer. Flat on the bed under the ceiling light the shrink-wrap reflects and the cover goes milky. The **warm lamp adds nothing** measurable (iPad auto white balance) and is one more glare source → **off**. Daylight by a window is still best.
- **File types:** JPG / JPEG / HEIC / PNG all work. Uploads from the iPad through copyparty arrive as full-size JPEGs (colour profile and rotation kept), ~2.5× bigger than HEIC — fine.

## 1. Haul story

### Design choices

**Two looks of the same 42 books** (scatter picked over "pile" on Oct 29; tidy kept as the calmer second view):

- **Scatter** — covers fill the whole page, shifted and tilted, white photo border.
- **Tidy** — one stack per series on a light page: "Fair haul · 23 + 30 Oct 2026 · 42 books · 20 series".

**Receipts instead of a title sticker** (chosen from four stickers: receipt / ticket stub / starburst / washi tape):

- **One receipt per visit**, taped on, zigzag bottom, barcode. Top **FAIR HAUL**, big **Round 1 / Round 2** ("Day 2" sounds like back-to-back days), the date, **Books** then **Light novels / Manga** (from the purchase dates in the app: Round 1 = 16 = 6 LN + 10 manga, Round 2 = 26 = 0 LN + 26 manga).
- **A joke instead of "Thank you"**: Round 1 "See you at round 2?", Round 2 "You won't finish these before the next fair" (spares: Wanna go again? · Round 2 loading… · You bought a lot! · This exceeded my budget · Shelf space: 0).
- **The seal** across both receipts: blue rubber-stamp ink with speckle, **HAUL / OCT 2026** in the middle, **"I WON'T REGRET MY PURCHASE ✦"** around the ring.
- **No fair name or venue anywhere** — a stamp with the fair's name could look official.
- **Receipts at 82 %** of their mock-up size: at 100 % they looked too big next to 360 px covers; 82 % ≈ one cover wide.

**Priority = tiers** (`covers/_tiers.txt`, replaces the `top1_` / `top2_` file prefixes): **TOP** ≤ 3 (this fair: รักครั้งนี้ไม่เห็นเหมือนที่ฝันไว้ 1, Girls x Vampire 1, BIG LOVE 1), **HIGH** ~6–10, everything unlisted **COMMON**; shuffled inside each tier. A list beats renaming photos and is easy to change later. A series name alone means all its fair volumes (careful with long series).

**Scatter layout** (picked: shuffle 7, covers 360 px wide, receipts 82 % → `haul-scatter-7-360-r82.png`):

- **Big covers, commons may hide.** The first try fit all 42 at ~280 px and left a gap at the bottom; bigger covers look better and a hidden common still shows in the video.
- **A jittered grid that runs past every edge** → no background shows anywhere. Commons that don't fit the grid lie underneath (only seen in the video).
- **TOP = three fixed homes below the receipts**: two side by side, the third lower in the middle (it overlaps only the bottom edge of the other two, never a face or title); 4 % bigger, tilt mostly removed, drawn last.
- **HIGH** takes the grid spots that are neither under a receipt nor under a TOP cover; when those run out (big covers leave ~4), the spots peeking out around TOP.
- **Pins** keep a cover exactly where a liked shuffle put it (`PINS` in `haul.mjs`): เพียงได้รักตราบสิ้นลมหายใจ 5 peeking out bottom-left in shuffle 7. The shuffle a pin comes from renders unpinned, so it stays exactly as picked.

**Tidy layout** — 4 columns, rows in tier order (TOP in the middle of the first row, HIGH around it):

- **Tower** for a series with 4+ books in the haul: the volumes lie flat as a pile of spines (series name + volume number on each, `EX` for an extra), the **highest regular volume leans in front** (an extra stays in the pile).
- **Book block** for 2–3: the front cover with page edges behind it, one line per book.
- **Single**: one book's depth.
- A **"vol. 1–8 +1 extra"** badge on every stack of 2+. **Spine colour** = the most colourful part of the cover.
- **Books sized by type**: a manga is ~13 % narrower and ~20 % thinner than a light novel.

**Wrapped sets → web covers.** Two sets were still shrink-wrapped (ให้เป็นแฟนได้ไง LN vol. 8 + 8.5 รวมตอนสั้น + 8.6 รวมตอนพิเศษ; MaoMao 17 + เสี่ยวหลาน 1). The book you can see gets a photo; hidden ones use the **official cover from the publisher's shop** (animagshop.com) as `covers/web_<name>`. Rules: your photo wins over a `web_` cover for the same book; a photo counts only while it is still in `covers/` (move it to `_spare/` to switch); `web_` covers are never cropped. tawawa 11 / 12 also use web covers by choice (whiter than the photos).

### The video

`haul-scatter-7-360-r82-anim.mp4` — 12.8 s, 1080×1920, 30 fps.

1. **Empty page** (no sticker, no counter).
2. **Covers drop series by series** — not by round (เพียงได้รัก spans both rounds) and not at random. Series go in the order they sit in the stack, bottom first, and each series' covers bottom first. Each cover falls 0.45 s with a little spin; volumes of a series 0.09 s apart.
3. **A beat (0.42 s) around every series of 2+ books** marks "new series"; **singles flow as a quick run (0.16 s)** — 12 of the 20 series are one book, a beat after each would drag.
4. **Round 1's receipt, then Round 2's** drop in with a damped swing; then **the seal thunks** (1.3× → 1× with a small shake).
5. **2.2 s hold** (3.5 s was tried).

**The last frame is exactly the picked still** — stacking never changes during the video, only _when_ each cover appears (checked: 99.6 % identical pixels, the rest ≤ 3/255). The price: a cover that drops after one lying on it slides in underneath; ordering series bottom-up keeps that rare.

### Workflow (next fair)

1. **Data** — copy production into the local DB (never test against Neon): `npm run db:backup`, then restore the newest `temp/backups/prod-*.dump` into `local` (it is Postgres 18 → convert with `pg_restore -f` in a `postgres:18-alpine` container, drop the `SET transaction_timeout` line, load with `psql` in the local container; back up `local` first). Then list the fair's books:

   ```sql
   select case when (b.bought_at at time zone 'UTC')::date = '<round 1 day>' then 'R1' else 'R2' end,
          case s.type when 'light_novel' then 'LN' else 'manga' end,
          s.short_name || ' ' || <volume as text> || '.jpg', coalesce(b.title, ''),
          case when b.is_draft then 'draft' else '' end
   from books b join series s on s.id = b.series_id
   where b.source_event_id = <fair id> order by 1, s.short_name, b.volume_number;
   ```

   → `temp/fair-stories/_work/fair-books.tsv` (`|`-separated). The same list, one name per line, goes to `covers/_names.txt` for the photographer.

2. **Photos** — one cover per book in `covers/`, named `<series> <volume>.jpg` (a unique part of the name is enough; extras by their number, `8.5`). Priority in `_tiers.txt`. Claude checks every book has a cover (photo or `web_`).
3. **Crop** — decode the photos (`_work/haul/src/<id>.png`, `index.txt` = id → file), read a **rough box per photo** off a gridded contact sheet into `_work/haul/boxes.json`, then
   `python -I haul-crop.py <src> <boxes.json> <crop>` — finds each edge exactly (strongest colour step near the rough line), fits a line per side and unwarps the cover to a rectangle (fixes slight tilt). **Check the aspect ratio** it prints: a book cover is ~0.70; 0.6 or 0.8 means a wrong rough edge (cut cover or stack included) → re-read that box closer (5th number in the box = narrower search band) and run again for those ids.
4. **Stills** — `node haul.mjs ../fair-stories ../fair-stories/out/haul scatter:<seed>:<cover px>:<receipt scale> tidy:<seed>` (e.g. `scatter:7:360:0.82`). Try several seeds; pin covers you like.
5. **Video** — `anim:<seed>:<px>:<scale>` (~3 min to render); compare its last frame with the still (`_work/haul/<name>.last.png` vs `<name>.raw.png`).

## 2. Goods showcase (Kaguya)

The **Cosmic Princess Kaguya random stickers** (Phoenix Next) got their own story: outer box front and back, the inner envelope (wax seal side and line-art side), two sticker sheets and the random die-cut sticker.

### Design choices

- **Photos only, no text or labels** — the items speak for themselves.
- **Page:** the app's Stone background with faint diamond tiles in the **wax-seal pink**.
- **Every photo cropped to the object, just inside its edges**, so it reads as the thing itself, not a photo of a bed.
- **Layouts tried:** six blocks (sheets first), seven (bento), eight (grid) — then **your sketch: an overlap layout** (picked):
  - both sticker sheets big and nearly straight, the **outer box front across the middle on top of both**, bigger than the rest;
  - the inner envelopes and the box back **tilted and hanging off the corners**;
  - the **die-cut sticker cut out** of the bed sheet (bottom right), with its own outline and a soft shadow;
  - **every item at its real shape** (no cropping into boxes) and roughly real relative size (an open sheet ≈ twice an envelope).
- **Your adjustments:** what covers what was tuned so the **faces on the sheets stay visible** — the line-art envelope moved off the holo sheet's top-left girl; the seal envelope tucked into the top-right corner, overlapping only the hair of the panel's girl (the holo sheet shrank a little and moved down to make room); the die-cut sticker moved right off the woman's face on sheet 2.

### Workflow

1. Photos in `Kaguya/` (HEIC from the iPad is fine). Pick the closest shot of each view.
2. Crop boxes per photo in `kaguya.mjs` → `PHOTOS` (full-resolution pixels, read off gridded previews; check the edges on a contact sheet with a red background).
3. A die-cut item on a plain dark background: `python -I cutout.py <in> <out.png> [margin]` — **colour mask**, not brightness (a navy sheet has a strong blue channel and lit folds as bright as the sticker): the sheet is "blue ≥ green, red ≤ green"; every sticker colour isn't. Holes filled, biggest blob kept, edge softened.
4. Layouts in `kaguya.mjs` → `LAYOUTS` (rows of blocks) and `COLLAGES` (`[item, centre x, centre y, width, tilt]`, later items on top).
5. `node kaguya.mjs <Kaguya dir> <work dir> <out dir> [layout]`.

The same tool fits any "one item, many sides" haul (a box set, a merch bundle): new crop boxes, a new collage list.

## 3. Color hunt

A friend built a **color-hunt card site** (it fills a 3×3 card and exports the story); this fair: **you = green**, your friend = mustard yellow `#FFDB58`. Claude's part is picking, cropping and grading the photos, not the card.

### Design choices

- **Nine photos, mostly green, with red jokes** — you're red–green colour blind; this card has **two reds, in opposite corners** (slots 1 and 9).
- **Square crops on the green thing**, high resolution (the site takes big images and can crop, but square beforehand is cleaner).
- **Four grades to choose from:**
  - **subtle** — the shared grade;
  - **punchy** — the target colour pushed;
  - **pop** (picked) — only the target hue keeps its colour, the rest drops to 30 % saturation, fading more toward the edges so the middle object leads;
  - **pop-max** — the rest fully grey.
    Red photos pop red instead. The pop doesn't turn everything green: it keeps colour only where something actually is green (barely coloured pixels — white paper, grey floor — don't count).
- **Final nine** (`out/hunt/final/1–9.jpg`, slot order): red tag 193 · rally stamp (the two characters) · Diary of a Wimpy Kid / big green letters (comic) · คนที่เธอปิ๊งความจริงไม่ใช่ผู้ชาย 1 · Ivan Shishkin forest / fair poster with the green hills · green crates (a little closer; `8-normal.jpg` = wider) · โกริ เด็กหญิงผมแดง.
- **The card's dot colour** is sampled from the green photos themselves (average of their saturated green pixels in the chosen grade) → **`#4C962F`**, so it matches the photos instead of a textbook green.
- Notes: the yellow fair poster (102845) reads mustard / olive, not green; the rally log had only two green stamps.

### Workflow

1. Candidates in `hunt/` (`red_` in front of the joke picks).
2. Square crop per photo in `hunt-grade.mjs` → `CROPS` (`[centre x, centre y, side]` as fractions; `name#part` for a second crop of one photo).
3. `node hunt-grade.mjs <hunt dir> <work dir> <out dir> [one crop]` → every photo in all four grades under `out/hunt/<grade>/` (~1 min for 20).
4. Pick nine + the grade from comparison sheets, copy them as `final/1–9.jpg` in slot order, sample the dot colour from the green ones.

## 4. Frieren exhibition (7 Dec 2026)

One visit to **FRIEREN : BEYOND JOURNEY’S END EXHIBITION** (JAM SPACE, MBK Center Fl. 4, 31 Oct 2026 – 3 Jan 2027) → one collage story in the Kaguya family (photos only, overlap layout), but mixing **exhibit photos, comic wall panels and merch**. Photos (26, phone squares of 2992 / 6112 px) in **`temp/frieren/`**, scratch in `_work/`, results in `out/`.

| Final file (`temp/frieren/out/`) | What                                                 |
| -------------------------------- | ---------------------------------------------------- |
| `frieren-4b-washi-day.png`       | **Picked:** cream page + washi-tape title            |
| `frieren-4-swap-day.png`         | Same, no title                                       |
| `frieren-4-swap-night.png`       | Navy page, no title                                  |
| `../magic-circles/`              | The six magic circles: SVG + 4000 px transparent PNG |

### Design choices

- **The comic panels** (exhibition wall pieces: a framed anime still with the character popping out of the frame, a speech bubble beside it) are cut out as **die-cut stickers**. Tried **with their bubbles** vs **frames only** → **frames only**, plus the one bubble you liked: **"Maybe I’ll stay for around 10 years"** (`Comic_like_3`), its tail pointing at its frame. Bubbles running out of the photo (Aura, the Stark "How strange") were never usable.
- **Three piece looks:** exhibit photos = a print with a 12 px white border; cut-outs = sticker with a **round white outline** + soft shadow; merch = its real shape with a soft shadow, no outline.
- **Layout picked: draft 4 "swap"** — the figure diorama (Himmel kneeling to Frieren, `Hero.jpg`) big on top, the key-visual wall (`Hero_2.jpg`) lower right, the bubble + its frame top right, the other frames around; the **notebook** replaced the mimic chest. Earlier drafts kept in `out/`: 1 bubbles, 2 frames, 3 visit + merch, 5 other photos (giant balloon Frieren, three-friends standee), 6 key visual in the centre.
- **Page: a solid colour with magic circles** instead of the Kaguya diamond tiles (your idea). **Day = cream `#f4f1ea`, gold circles `#b08848` (picked)**; night = navy `#1d2a44`, gold `#c9a45c`. 14 circles: big ones faint and hanging off the edges, small ones stronger in the gaps; line width scales with √(1000 / size) so small circles keep their lines.
- **Magic circles: six original designs** (octagram, pentacle, hexagram, heptagram, squares, trine) built from rings, regular polygons, star polygons, orbs, tick rings and a ring of made-up glyphs. Your reference was a watermarked stock image — used for the style only, nothing copied.
- **Title = washi tape** (from the haul round's sticker mock-ups, `designs.mjs` S4): **"FRIEREN : Beyond Journey’s End" / "EXHIBITION · 7 DEC 2026"**, mint striped tape across the top edge of the diorama photo. The event's name as you gave it: **FRIEREN : BEYOND JOURNEY’S END EXHIBITION**. Google Sans, not the poster's logo type; **no venue**, like the haul's no-fair-name rule. Also made: a **ticket stub** (ADMIT ONE / FRIEREN : / Beyond Journey’s End / EXHIBITION, navy stub DEC 07 2026) + round badge, and the **round badge** alone (name around the ring, VISITED + date inside) — `out/frieren-4a-ticket-day.png`, `-4c-badge-day.png`. The haul's **ink stamp vanished on the dark photo** (ink = multiply, shows only on light paper) → a paper badge instead.
- **Dark merch night shots** (postcard, notebook, board) brought up to a clean white from **their own paper** (98th-percentile brightness inside the object → ~246; gain ≈ 1.3–1.4, which also removes the grey-blue cast), then the shared grade.
- **Left out:** the Apothecary Diaries keychains (not Frieren), the blanket, the staffs display, Flamme, the party standees, the mimic-chest photo — all cut and graded, ready to swap in.

### Cutting the comic panels (what worked)

1. **Hand outline** — polygon points read off `zoom.py` views (points in the view's pixels, 1000 px long side). Fine for straight frames; **angular on curves** (hair, horns, bubbles) — every curve below got replaced.
2. **Speech bubble** — white inside + a dark outline band of constant width: find the bright inside (holes from the text filled, biggest blob), **grow it by the band** (46 px at 6112 px), smooth → a clean curve with the full dark outline.
3. **Snap pop-outs to their real edge** — from a loose version of the outline, **flood the wall in** through wall-like pixels; whatever stops it is the piece. Light walls (bottle, Stark, still fighting, mimic): wall = brighter than 78 → the printed black outline stops it. **Dark red walls** (Fern, Aura): wall = R − G > 30–35 and R − max(G, B) > 18 → hair, horns, black outlines and frame are neutral or bluish (Fern's brown bag, R − G ≈ 26, stays). The flood may go at most 110 px inside the drawn line; mortar specks go (open + biggest blob).
4. **Frames stay straight** — each frame is its own four-corner shape (corners checked on corner zooms); only the parts near where the drawn outline pops out keep the snapped edge. Without that, the frame's shadow on the wall comes along as jagged tabs.
5. **Round white outline** in the page: an SVG filter (blur the alpha, threshold just above zero, white under the piece). Four offset CSS drop-shadows made a slightly boxy outline on curves.

### Workflow

1. Photos into `temp/frieren/` (any names). `python -I grid-prev.py <dir> <dir>/_work/prev` for gridded previews; `python -I zoom.py <photo> <out> x0 y0 x1 y1 [step] [px]` for close views (grid labelled in full-photo percent).
2. Pieces in **`frieren-pieces.py` → `PIECES`**: `photo` (box in %), `cut` (polys; `frame`, `snap`, `snap_opts`, `open`; `white=True` for merch corners), `bubble` (rough outline + `band`). Run `python frieren-pieces.py <dir> <dir>/_work [keys…]` — **not `-I`** (numpy lives in the user site-packages). Check cut-outs on a red background.
3. Layouts in **`frieren.mjs` → `LAYOUTS`** (`[piece, centre x, centre y, width, tilt]`, later on top; `@washi` / `@ticket` / `@badge` / `@stamp` = title stickers), `CIRCLES`, `THEMES`. Run `node frieren.mjs <dir>/_work <dir>/out <layout|all> <day|night>` → `frieren-<layout>-<theme>.png` with grain.
4. Circles alone: `node magic-circles.mjs <outDir> [px] [colour]`.

## Gotchas met on the way

- **HEIC from Apple devices is a tile grid** (e.g. 48 tiles of 512 px); ffmpeg stitches it with its own filtergraph, so decode to PNG first, then crop / grade.
- **Headless Edge `--screenshot`**: the launcher can exit before the file is written — wait for the file; it can also still hold its profile folder — use a fresh folder per render and ignore a failed cleanup.
- **Edge detection needs a decent rough box**: if a rough edge is off by ~5 % the strongest step can be the book stack or a line in the artwork; the aspect-ratio check catches it.
- **Thai text in Windows consoles** breaks Python's `print` (cp1252) — read such output from a file instead.
- **`python -I` hides the user site-packages** (numpy) — fine for the Pillow-only scripts that read photos; run `frieren-pieces.py` without it.
- **An ink stamp (`mix-blend-mode: multiply`) disappears on a dark photo** — put it on paper (a badge) or on the page.
- **Transparent PNGs from headless Edge**: `--default-background-color=00000000` and a transparent page.

## Next time

- Pick the hunt colours and the shot list (covers, goods) before the fair; shoot covers the same evening with the standing-book setup.
- Possible app features, parked: a **Haul story** next to the pile stories (needs a cover image per book, i.e. image storage); the haul on the bookfair's page.
