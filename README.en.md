<p align="center">
  <img src="Sources/Tendedero/Resources/Artwork/Picline-AppIcon.png" width="128" alt="Picline">
</p>

<h1 align="center">Picline</h1>

<p align="center">
Hang the pictures you need at the top of the screen and take them back whenever you send or edit — consecutive screenshots no longer overwrite each other: hang each as you take it, then drag one or several away together.<br>
A photo line in the macOS menu bar — and you can hang several from a folder at once.<br>
macOS and Windows from the same source · works on every Space · 11 interface languages
</p>

<p align="center">
macOS 14+ · Windows 10 / 11 · free and open source
</p>

<p align="center">
<a href="https://github.com/Xinguangcuican/Picline/releases/latest"><b>↓ Download</b></a> ·
<a href="README.md">中文</a>
</p>

<p align="center">
  <img src="docs/demo/picline-demo.gif" width="880" alt="The pointer reaches the top of the screen, the line comes down, new screenshots hang on it one by one">
</p>

---

## What this is

Picline is a fork of [Tendedero](https://github.com/alejandrobujan/tendedero) by Alejandro Buján. The Picline branch (by 老张) strengthened how pictures are taken in: it reads third-party screenshot tools off the clipboard, merges duplicates across sources, and lets you choose which app opens a picture. This repository fixed the multi-Space bug, taught the line to stay quiet inside Mission Control, and added AirDrop, press-and-hold Quick Look, a Finder entry, and picking several photos out to use them together.

Two platforms, the same set of gestures:

| | macOS | Windows |
| --- | --- | --- |
| Lives in | Menu bar icon + a line at the top of the screen | Tray icon + a line at the top of the screen |
| Installs as | `Picline-0.3.7.dmg`, dragged into Applications | A single exe, no installer |
| Add to selection | `Command` | `Ctrl` |
| Interface languages | 11, switchable | Chinese |

---

## The two things it is for

### 1. Screenshot one, hang one, drag them all away at the end

The system clipboard only remembers the last picture. Take a second screenshot and the first is gone — so five screenshots in a row means saving each one, or going back to the folder to find them.

Picline hangs every picture on the line at the top of the screen instead. They sit side by side, and a new one does not push out the one before it. When you are done, click the ones you want, and drag the group into WeChat, Slack, Keynote, or any window that takes pictures — drag five across and five land there.

Nothing to save first, and no hopping between the window you are working in and a folder.

### 2. A folder of pictures, hung several at a time

A folder has a batch of pictures and you need three of them for one person, or for laying out in an editor — you should not have to drag them in one at a time.

Select those three in Finder and choose Open With → Picline; on Windows, select them and right-click "挂到 Picline". You can also hold a picture and drag it to the top of the screen, where the line comes down to take it. As many as you select is as many as get hung, and then you drag the group away as above.

What hangs is a copy, so the original can be moved or deleted afterwards and the card stays.

---

## Downloads

Everything is on the [Releases](https://github.com/Xinguangcuican/Picline/releases/latest) page.

| Platform | File | Notes |
| --- | --- | --- |
| macOS | `Picline-0.3.7.dmg` | Universal binary: Apple silicon and Intel in one package |
| macOS | `Picline-0.3.7.zip` | Same, for people who prefer a zip |
| Windows x64 | `Picline-0.3.0-win-x64.exe` | Nearly every 64-bit Windows |
| Windows ARM64 | `Picline-0.3.0-win-arm64.exe` | Snapdragon laptops and other ARM machines |
| Windows | `Picline-0.3.0-win.zip` | Both exes and the readme |

Neither build is code signed. On macOS, allow it once in Privacy & Security. On Windows, SmartScreen asks for "More info → Run anyway".

---

# macOS

## Install

1. Open `Picline-0.3.7.dmg` and drag `Picline` into Applications.
2. The first launch is blocked by Gatekeeper (no notarisation). Either allow it in System Settings → Privacy & Security, or run:
   `xattr -dr com.apple.quarantine /Applications/Picline.app`
3. The menu bar icon appears. Tick "Hang copied images" in the menu to start collecting.

## Bringing the line down

| Gesture | What happens | Since |
| --- | --- | --- |
| Pointer rests in the middle of the menu bar | The line comes down at once, with a 0.06 s buffer so a pointer merely passing through does not pull it out. The middle is a 320-point strip; the Apple menu, the app menus, Control Centre, the battery, Wi-Fi and the clock are not part of it, so clicking them is never blocked | 0.1.x; instant as of 0.2.6; narrowed as of **0.3.2** |
| Hold a key, then touch the menu bar | Bring the line down → "Only with a key held", choose `⌘` / `⌥` / `⌃` / `⇧`. Without the key nothing happens | **0.2.7** |
| An empty line stays away | With nothing hanging, touching the top does nothing, so reaching for the Wi-Fi menu is not blocked; the shortcut and the menu still open it. A picture being carried in is the exception: the line comes down to take it | 0.2.8 (0.2.5–0.2.7 came down) |
| Hold the button and drag a picture up | Once the pointer is within two menu bars of the top edge (about 64 / 50 points) the line comes down, dipping to meet it; let go and the picture hangs | **0.3.1** |
| The very first run | The line comes down by itself for nine seconds, saying what hangs on it and how to call it back | **0.3.0** |
| Click anywhere in the menu bar | Puts it away | 0.1.x |
| Pointer leaves for 0.2 s | Tucks itself away (**0.3.7**: cut from 0.5 s to 0.2 s); an empty line goes on the same frame. Only the menu bar, the rope strip and the cards themselves count as "on the line"; clicking or previewing a photo then moving away is also 0.2 s; a new capture's 1 s peek ends at once when the pointer touches the line | 0.1.x; empty line instant as of **0.3.1**; 0.2 s as of **0.3.7** |
| `Control + Option + T` | Show / hide; change it under Shortcut → Change Shortcut | 0.1.9 |

It comes down on whichever screen you touched the top of, drawn at that screen's scale. It stays out of the way over full screen apps unless you ask for it with the shortcut or the menu.

## The photos on the line

| Gesture | What happens | Since |
| --- | --- | --- |
| Click | Picks that photo out, with a ring around it | 0.2.6 |
| `Shift` + click | Picks the run between the last pick and this one | 0.2.6 |
| `Command` + click | Adds or removes one | 0.2.6 |
| Drag a picked photo | The whole group travels: several pictures sent to a chat, several files copied into a folder | 0.2.6 |
| Hold and drag sideways | Inside the line this moves that photo to another slot, the others stepping aside; only once the pointer leaves the line is it a drag to another app. The order is remembered | **0.3.4** |
| Double click | Opens with the app chosen under "Double click opens with", system default by default | 0.1.9 |
| Click the top-left preview button | Quick Look, arrow keys page through the whole line, without picking the photo first | **0.3.6** |
| Force click | Quick Look, arrow keys page through the whole line (press-and-hold preview is gone) | 0.2.1; preview button and force click only as of **0.3.6** |
| Middle button | Markup | 0.1.9 |
| Drag into an app | It gets a copy; the photo stays on the line | 0.1.x |
| Drag into a folder or the Desktop | The file goes there and leaves the line | 0.1.x |
| Drag onto the Trash | Deleted | 0.1.x |
| Click the top-right cross | Takes down that one photo | 0.1.x; moved to the top right as of **0.3.6** |
| Where the file goes | Screenshots this app made go to the Trash, recoverable; a photo hung from your own folder only leaves the line | 0.1.x; written down as of **0.3.0** |

## The right-click menu

Every item acts on what is picked out: three photos picked and one of them right-clicked means three of everything. Titles carry the count, e.g. "Save to Desktop · 3 photos".

| Item | What it does | Since |
| --- | --- | --- |
| Copy / Open / Quick Look / Markup | Copying lives only here now; a group is written as several files | 0.1.9; group-wide and click-no-longer-copies as of 0.2.6 |
| Show in Finder | Reveals the file, the whole group selected | 0.1.9 |
| Send via AirDrop | The system window lists nearby devices; a group goes in one go | 0.2.1 |
| Save to Desktop | Saves each one: photos from the line's own folder move, anything else is copied | 0.1.9 |
| Discard / Take down / Move to Trash | Off the line, and the file deleted only when it was the app's own copy | 0.1.9 |
| Take down everything to the left / right | Clears one side; greyed out while a group is picked | 0.1.9; greyed as of 0.2.7 |
| Take everything down | Empties the whole line | 0.2.6 |

## Updates

| What happens | Result | Since |
| --- | --- | --- |
| Twenty seconds after launch, then daily | The app asks GitHub itself; a newer build arrives as a system notification that opens the download page | **0.3.0** |
| One notification per version | It never nags again about something you ignored | **0.3.0** |
| The line at the top of the menu | "Picline x.y.z is available" while there is something newer | **0.3.0** |
| "Check for Updates…" | Asks on the spot and answers: download / later / already current / no network | 0.1.x (used to open a web page); real check as of **0.3.0** |

## Taking pictures in

- **Clipboard**: pictures copied by a screenshot tool, from a browser, or image files copied in Finder, with no folder to add. Tick "Hang copied images" to enable. Next to it, "Hang quietly" stops new images from dropping the line down.
- **Watched folders**: menu → "Also watch folders" → "Add Folder…". A screenshot tool's save folder or its temporary folder both work; dated subfolders are watched too.
- **System screenshots**: "Handle screenshots" points the macOS screenshot tool at the app's own folder and turns off the floating thumbnail; it is restored when you turn the option off or quit.
- **Duplicates**: matched on decoded pixels and orientation, so the same picture arriving from a folder, the clipboard or two tools hangs once. Cropped, annotated or recompressed counts as different. **Copying or capturing the same pixels again still brings the line down and plays the hang sound** so you know it arrived (since 0.3.7; the same shot arriving on both folder and clipboard channels within two seconds stays quiet).
- **Clipboard formats**: PNG, TIFF, JPEG, WebP, HEIC, HEIF, GIF, BMP and AVIF are read from the pasteboard; it is checked every 0.15 s, and a snapshot replaced mid-read is still delivered (since 0.3.7).

## Where pictures are kept

The default is `~/Library/Application Support/Picline/Screenshots`. Finder hides that folder — the personal Library is hidden until you hold `⌥` while opening the Go menu. "Show in Finder" on a card, or "Picture storage location → Open screenshots folder" in the menu, gets you there in one step.

To put them somewhere else — a work folder, an external drive — use "Picture storage location → Choose Folder…". The rules:

- Only pictures taken from then on are affected. Cards already on the line keep their files; nothing is moved.
- The choice is remembered across launches; "Default folder" puts it back.
- An unplugged drive, a deleted or renamed folder: the next picture falls back to the default folder instead of failing to hang, and your choice takes over again when the drive is back.

## Hanging a picture from Finder

Select one or more pictures, right-click → Open With → Picline. The picture is copied into the app and hangs on the line. Third-party file managers that offer Open With work the same way, and you can drag pictures onto the app icon.

**You can also drag them onto the line** (as of 0.3.1): hold a picture and drag it to the top of the screen. The line comes down to take it and a dashed outline shows where it will land. Several at once work. The press has to be held, the pointer has to actually move, and it has to reach within two menu bars of the top edge — which is why clicking the menu bar or resting a finger up there no longer brings the line down.

## Building from source

```sh
scripts/build-picline.sh release    # universal binary (arm64 + x86_64) in build/Picline.app
scripts/package-dmg.sh              # build/Picline-<version>.dmg
swift test --disable-sandbox        # 104 tests
swift scripts/check-strings.swift   # 83 strings × 11 languages
```

---

# Windows

> Every Windows release adds one to the last number, and carries into the middle one at 9 — `0.1.9` is followed by `0.2.0`, so nothing is ever as wide as `0.1.13`. Counting that way, this release is **0.3.0**; the four two-digit numbers before it (`0.1.10`–`0.1.13`) are `0.2.0`–`0.2.3`.

The Windows half has a repository of its own — [`Xinguangcuican/Picline-Windows`](https://github.com/Xinguangcuican/Picline-Windows) — where its history can be read on its own and where the Windows builds get their own releases. `windows/` here is a mirror of it.

The two version numbers move independently: macOS is on **0.3.7**, Windows on **0.3.0**. Both moved this time: the Mac gets the intake and retraction work (four clipboard gaps closed, copied text no longer hangs a picture, 0.2 s retraction, 1 s peek, the rope-and-cards keep zone, and the Hang quietly menu item); Windows 0.3.0 syncs the retraction feel (1 s peek, 0.2 s leave delay, keep zone limited to the rope and cards, a 1 s peek when the same picture is copied again). Clipboard polling and format fallback are macOS-only details: Windows is event-driven and already reads DIB/PNG/HDROP. The last release where both moved was 0.3.6 / 0.2.9, for the corner buttons.

## Install

1. Download `Picline-0.3.0-win-x64.exe` (most machines) or `Picline-0.3.0-win-arm64.exe` (ARM laptops).
2. Double-click it. Nothing is installed and no registry keys are written, apart from the optional Explorer right-click entry, which can be switched off and removes its own key.
3. SmartScreen stops the first run (unsigned): More info → Run anyway.

## Bringing the line down

| Gesture | What happens | Since |
| --- | --- | --- |
| Pointer rests at the very top of the screen | The line comes down (0.09 s buffer); with nothing hanging it stays away | 0.1.0; empty line ignored as of 0.2.0 |
| Hold a key, then touch the top | Tray menu → "贴顶唤出" → no key / `Ctrl` / `Alt` / `Shift`; the choice is remembered | 0.1.8 |
| Hold the button and drag a picture up | Within about 56 points of the top edge the line comes down, a dashed outline showing where it will land; let go and it hangs | **0.2.6** |
| Pointer leaves for 0.5 s | Tucks itself away; an empty line goes at once instead of waiting out the half second | 0.1.0; empty line instant as of **0.2.6** |
| `Ctrl + Alt + T` | Show / hide, **changeable**: tray → "快捷键：…", press the new combination (`Esc` cancels, `Delete` clears it) | 0.1.0; changeable as of 0.1.9 |
| `Ctrl + Alt + Shift + Q` | Quit | 0.1.0 |

## The cards on the line

| Gesture | What happens | Since |
| --- | --- | --- |
| Click | Picks the card out, with a blue ring | 0.1.5 |
| `Shift` + click | Picks everything between the two | 0.1.5 |
| `Ctrl` + click | Adds or removes one | 0.1.5 |
| Drag a picked card | The whole group travels; dropping it in a chat window sends them all | 0.1.5 |
| Double click | Full screen preview: desktop dimmed, picture as large as possible, name and pixel size underneath | 0.1.5 |
| Click the top-left preview button | The same full screen preview without selecting the card first | **0.2.9** |
| Arrow keys in the preview | `←` `→` step through the line, `Home` / `End` jump to the ends, the caption reads "3 / 7 · name · size"; `Esc`, space or a click closes it | 0.2.3 |
| Hover | A preview button appears at the top left and a small cross at the top right; both grow and deepen their shadow under the pointer. The eye opens the full screen preview, the cross takes that card down | 0.1.3; preview button **0.2.9** |
| Drag a card out | Into WeChat or QQ to send it, onto the Desktop or a folder to keep a png | 0.1.4 |
| Right-click | See below | 0.1.3 |

## The right-click menu

| Item | What it does | Since |
| --- | --- | --- |
| Preview / Copy picture / Copy as file | Copy picture writes `CF_DIB`, so `Ctrl + V` in WeChat sends it; copy as file writes `CF_HDROP` | 0.1.3 |
| Save to Desktop / Show in Explorer / Open with default viewer | Saves a png, reveals the file, hands it to the default viewer | 0.1.3 |
| **Markup** | Opens the file in Paint; the card follows the save, and a missing Paint is reported instead of doing nothing | 0.2.3 |
| Take down this / everything to the left / to the right / everything | Off the line; both side items grey out while a group is picked | 0.1.3; greyed as of 0.1.7 |
| **Group-wide** | Three cards picked, right-click any one: "Save to Desktop (3)" saves three | 0.1.6 |

"Copy picture" is the exception: a clipboard holds one bitmap, so it copies the card that was right-clicked. Use "Copy as file" or a drag for several.

## Taking pictures in, and the rest

| Feature | Notes | Since |
| --- | --- | --- |
| Clipboard | DIB from screenshot tools, PNG from browsers and tools, image files copied in Explorer | 0.1.1 |
| Explorer right-click "挂到 Picline" | Select pictures, right-click, they hang on the line; no need to start the app first (Windows 11: "Show more options") | 0.1.2 |
| Drag a picture to the top edge | The line comes down to take it, with a dashed outline where it will land; several at once work | **0.2.6** |
| Drag sideways | Over the line this moves that photo to another slot; only off the line is it a drag to another app. The order is remembered | **0.2.8** |
| Picture storage location | Tray → "Picture storage location" → "Choose Folder…"; new pictures go there. Unset, it is `%TEMP%\Picline`; an unplugged drive or a deleted folder falls back to it | **0.2.7** |
| Tray menu | Show / hide, take everything down, reveal key, Explorer entry on/off, quit | 0.1.2 |
| Several screens and scaling | Comes down on the screen you touched, drawn at that screen's scale | 0.1.2 |
| Full screen and single instance | Stays away over full screen apps; double-clicking twice does not make two lines | 0.1.2 |
| **Launch at login** | One tick in the tray menu, one value under `HKCU\\...\\Run`, removed when unticked | 0.2.3 |
| **Check for updates** | Tray → "检查更新…"; asks GitHub in the background and compares the Windows version read from the asset names, not the macOS tag | 0.2.3 |
| **Tray icon** | Its own icon instead of the generic system one; follows light and dark, fades when the line is empty | 0.2.1; one colour as of 0.2.2 |
| **WebP / HEIC / AVIF** | Falls back to the system WIC when GDI+ cannot read it (HEIC needs the HEIF extension installed) | 0.2.3 |

## Building from source

The source is in [`windows/`](windows/): Rust with hand-written Win32 and GDI+ bindings, no runtime to install. Both architectures are cross-compiled from a Mac with llvm-mingw:

```sh
cd windows
scripts/build-win.sh both     # dist/Picline-<version>-win-{x64,arm64}.exe
```

---

## How macOS and Windows differ

The two builds are aligned item by item, but some gestures are native to one platform. This is the whole list, nothing hidden:

| | macOS | Windows |
| --- | --- | --- |
| Double click | Opens the file in the default or chosen app | Full screen preview window |
| Quick Look / Markup | Yes: top-left preview button or force click to look, middle button for Markup | Yes: top-left preview button to look (double click still opens the full screen preview); Markup yes (right-click → "标记", through Paint, saved back to the file) |
| AirDrop | Yes | No; copy the picture and paste it, or drag the card out |
| Add to selection | `Command` | `Ctrl` |
| Reveal shortcut | Editable, default `⌃⌥T` (menu bar → Shortcut → Change Shortcut) | Editable, default `Ctrl + Alt + T` (tray → 快捷键：…, press the new combination) |
| Hanging a picture | Finder → Open With → Picline, or drag a picture to the top of the screen | Explorer right-click → 挂到 Picline, or drag one to the top of the screen (as of **0.2.6**) |
| Interface language | 11 languages | Chinese |
| Image formats | Anything ImageIO decodes, webp and heic included | Anything GDI+ or the system WIC decodes (webp and heic depend on the codecs installed) |
| Virtual desktops | Works on every Space | The window does not follow a desktop switch |
| Launch at login | A menu tick | A tick in the tray menu (writes one HKCU Run value) |

---

## Recent versions

The full history is in [`CHANGELOG.md`](CHANGELOG.md) (Chinese).

- **0.3.7 — 2026-12-31 (macOS 0.3.7 / Windows 0.3.0)** Four clipboard intake gaps closed: **repeated pixels are acknowledged** instead of silently swallowed (still one card; the line comes down and plays the hang sound, while the same shot arriving from folder and clipboard within two seconds stays quiet); **HEIC / HEIF / GIF / BMP / AVIF** bitmaps are accepted; polling drops from 0.5 s to **0.15 s** and a snapshot replaced mid-read is delivered with an immediate re-read; **`fileURL` falls back to the bitmap** when it does not parse or the file is gone (existing non-image files and remote URLs are still skipped). **Retraction is now 0.2 s everywhere**: leaving after a hover, leaving after resting on the line, and leaving after a click or preview all tuck up in 0.2 s; a new capture's peek is 1.0 s, ends on its frame, and cancels the moment the pointer touches the line; a new top-level **Hang quietly** menu switch hangs new captures without pulling the line down; the keep zone shrinks from the full-width 210 px top band to the menu bar, the rope strip and the cards. **Copying text no longer hangs a picture**: a TIFF preview that accompanies text without an embedded-picture marker in HTML/RTF is ignored. **Windows 0.3.0** syncs the four items that apply there: peek 1.6 → 1 s, leave delay 0.5 → 0.2 s, keep zone narrowed from the full-width band to the rope strip and cards (12 px margin), and a repeated picture now peeks for 1 s instead of vanishing silently. Windows is event-driven and already reads DIB/PNG/HDROP, so polling, format lists and the fileURL fallback did not apply.
- **0.3.6 — 2026-12-31 (macOS) / 0.2.9 (Windows)** The card's corner buttons moved: the top-left corner is now a **preview button** (an eye that opens Quick Look with one click, no need to pick the photo first), and the **cross moved to the top right**. Both buttons lift a little and deepen their shadow under the pointer. On the Mac, **press-and-hold preview is gone** (trackpad force click stays, so does middle-click Markup), and **double click still opens** the photo. Windows moves to 0.2.9 with the same corner buttons; double-click preview is unchanged.
- **0.3.5 — 2026-12-13 (macOS only, Windows stays 0.2.8)** Fixes the line refusing to come down from the top of the screen. Coming down has to pass a check that the screen has no Mission Control overview on it, and that check only looked at window size: does the Dock own a window covering 90% of a display? On macOS 15.7 it always does — a standing backdrop at level 20, named "Dock" — so the check was true for good. Hovering did nothing, and the menu item or `⌃M` pulled the line down only to have it retracted on the next frame. The level is now part of the test: only windows between levels 0 and 19 count, which is what the overview actually adds, one per display. Introduced in 0.3.2; 0.3.2–0.3.4 are all affected.
- **0.3.4 — 2026-11-19 (macOS) / 0.2.8 (Windows)** Photos on the line can be dragged sideways into another slot: the one under the pointer follows it, the others step aside, and the order is remembered. There is one rule — while the pointer is still over the line it is moving a photo; only once the pointer leaves is it a drag to another app. So sending one to a chat works exactly as before, and the photo stays on the line, ready to be sent to the next person too. A picked group moves together. Windows moves to 0.2.8.
- **0.3.3 — 2026-11-19 (macOS) / 0.2.7 (Windows)** Pictures can be saved wherever you like: the menu's "Picture storage location" submenu picks a folder, a work folder or an external drive, and new pictures go there. Pictures already on the line stay exactly where they are — nothing is moved. The choice is remembered; an unplugged drive or a deleted folder falls back to the default so a picture still hangs. Windows moves to 0.2.7 with the same submenu and the same rules.
- **0.3.2 — 2026-11-11 (macOS only, Windows stays 0.2.6)** The line no longer comes down inside Mission Control, App Exposé or Launchpad, where dragging a window to another desktop is the same held-button-crossing-the-top-edge gesture as carrying a picture up, and the drop belongs to the spaces bar rather than to the line. The hover zone also shrinks from the whole menu bar to a 320-point strip in the middle, wider than the notch, which hands the Apple menu, the app menus, Control Centre, the battery, Wi-Fi and the clock back to the system. Dragging a picture in still uses the full width.
- **0.3.1 — 2026-11-06 (macOS)** Pictures can be dragged in: hold one in Finder, drag it to the top of the screen, and the line comes down to take it, with a dashed outline showing where it will land. The catching strip is two menu bars tall, so window drags and text selections no longer summon the line. A press counts as carrying only if it is held and actually moves, and an empty line leaves the moment the pointer does.
- **0.3.0 — 2026-11-05 (macOS) / 0.2.5 (Windows)** Picline finds its own updates: a system notification, a line at the top of the menu, and a check that answers on the spot. The first run introduces itself for nine seconds. Windows stops leaving a temporary PNG behind on every drag, and taking a card down recycles the files the app made for it.
- **0.2.9 — 2026-11-04 (macOS) / 0.2.4 (Windows)** The Windows build catches up: arrow keys page through the preview, the tray icon fades when the line is empty, launch at login, check for updates, "mark up" through Paint with the card following the save, and WebP / HEIC / AVIF loading. macOS code unchanged. The Windows build also moved to single-digit numbering — after `0.1.9` comes `0.2.0` — which puts this release at `0.2.4`.
- **0.2.8 — 2026-11-04** An empty line no longer drops when the pointer reaches the top, so the Wi-Fi menu is no longer covered by a bare rope. With photos hanging nothing changed; the shortcut, the menu and a new screenshot still bring it down. The Windows build also got its own icon, instead of the generic system one; the tray uses a one-colour version that flips with a light or dark taskbar.
- **0.2.7 — 2026-11-02** Bringing the line down can require a key to be held (`⌘` / `⌥` / `⌃` / `⇧`; `Ctrl` / `Alt` / `Shift` on Windows). The Windows shortcut is no longer fixed either: press a new one in the tray.   Both side items grey out while a group is picked. The Windows source now lives in this repository.
- **0.2.6 — 2026-11-02** Pick several photos out: `Shift` to extend, drag the group, right-click a group and the menu acts on all of it with the count in the title. A click no longer copies. The line comes down the instant the pointer touches the menu bar. "Take everything down" joins the card menu.
- **0.2.5 — 2026-11-02** An empty line comes down too, so the app never looks dead.
- **0.2.4 — 2026-11-02** Finder entry moved to Open With, which is reliable, instead of the Services menu.
- **0.2.3 — 2026-11-02** Finder service and intake fixes.
- **0.2.2 — 2026-11-01** Release-pipeline check; identical to 0.2.1.
- **0.2.1 — 2026-11-01** AirDrop and press-and-hold Quick Look.

## How the multi-Space bug was fixed

An `NSPanel` with `canJoinAllSpaces` can get pinned to one Space for good after an `orderOut` / `orderFront` cycle — that is upstream [issue #80](https://github.com/alejandrobujan/tendedero/issues/80). The fix is not to repair that window but to **rebuild it when it turns out not to be on the current desktop**. All of it lives in `Sources/Tendedero/AppDelegate.swift`, 31 lines; everything since is built on it.

## Lineage

```
Tendedero (Alejandro Buján, MIT)
└─ Picline 0.1.9 (老张: clipboard and intake)
   └─ Picline 0.2.0 (fix: multi-Space, upstream issue #80)
      ├─ 0.2.1 (new: AirDrop, press-and-hold Quick Look)
      ├─ 0.2.2 (check: release pipeline, otherwise identical to 0.2.1)
      ├─ 0.2.3 (new: Finder Services entry; intake fixes)
      ├─ 0.2.4 (change: Open With instead of Services)
      ├─ 0.2.5 (new: an empty line comes down too)
      ├─ 0.2.6 (new: click to pick, ⇧ to extend, ⌘ to add; group drag and group menus)
      ├─ 0.2.7 (new: the reveal can require a held key; rebindable shortcut)
      ├─ 0.2.8 (change: an empty line no longer sits at the top edge)
      ├─ 0.2.9 (the Windows build catches up; macOS untouched)
      ├─ 0.3.0 (new: the app asks GitHub for updates; a first-run introduction)
      ├─ 0.3.1 (new: drag a picture to the top edge and it hangs; change: a two-menu-bar catching strip)
      ├─ 0.3.2 (fix: no line inside Mission Control, App Exposé or Launchpad; change: the hover zone is the middle 320 points)
      ├─ 0.3.3 (new: pictures can be saved anywhere, including an external drive; existing cards stay put)
      ├─ 0.3.4 (new: drag a photo sideways to another slot; over the line it moves, off the line it is dragged away)
      ├─ 0.3.5 (fix: the line would not come down from the top — the overview test now reads the window level, so the Dock's standing backdrop no longer counts)
      ├─ 0.3.6 (change: preview button at the top left, cross moved to the top right, hover shadows; press-and-hold preview removed, double click kept)
      ├─ 0.3.7 (fix: clipboard duplicates, formats, polling, fileURL fallback, copied text not a picture; change: 0.2 s retract, keep zone to rope and cards)
      │
      └─ Picline for Windows: 0.1.0 → 0.2.9 (20th build)
            Rust + Win32, its own repository, the same gestures as macOS; 0.2.9 is the Windows half of 0.3.6
```

Within a tier the versions run downwards in time. The earlier detail lives in [`CHANGELOG.md`](CHANGELOG.md) (Chinese), one section per version, each split into new / changed / fixed.

This repository only adds features and the multi-Space fix. The names and icons are not covered by the MIT licence; see [`NOTICE`](NOTICE).

## Licence

MIT, original copyright Alejandro Buján. The Tendedero and Picline **names and icons are not part of the MIT grant**. This project keeps the Picline name and its own icon and is not an official release or endorsement by upstream or the original author.
