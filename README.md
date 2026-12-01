# Shadow Wallpaper

A live wallpaper for Windows 10/11: monochrome stripes that move with your mouse and bounce to your music, a liquid-glass clock, a Mac-style Launchpad with a smart search bar, and Apple Music-style live lyrics.

Runs on [Lively Wallpaper](https://www.rocksdanister.com/lively/) (installed for you if it's missing).

| | |
|---|---|
| ![The clock](docs/clock.jpg) | ![Launchpad](docs/launchpad.jpg) |
| **The clock** — liquid glass over stripes that move with your mouse | **Launchpad** — all your apps, sorted by use |
| ![Now Playing: a song](docs/song.jpg) | ![Now Playing: a music video](docs/video.jpg) |
| **Now Playing** — the cover, time-synced lyrics, stripes lit in the cover's colour | **Music videos** — the video itself, in step with the music |
| ![Search answers](docs/search.jpg) | |
| **Search** — answers right in Launchpad (`wiki black hole`) | |

## Install

Download `Shadow-Wallpaper-Setup-<version>.exe` from [Releases](../../releases/latest) and run it. Click **Install**,
and it does the rest, with a progress bar for each step:

1. **Lively Wallpaper**, the engine Shadow runs on, if you don't have it (with the .NET and Visual C++ runtimes it needs).
   Windows asks for permission **once** for this; it's the only step that needs it.
2. **Apple's SF Pro font**, downloaded from Apple onto your PC (about 220 MB).
3. The wallpaper itself, Launchpad and Now Playing.

It takes a few minutes, mostly downloading. Shadow itself installs for your user only (no admin).

Or with a package manager:

```powershell
winget install jeetkapiljain5-max.ShadowWallpaper
```

```powershell
scoop bucket add shadow https://github.com/jeetkapiljain5-max/shadow-wallpaper
scoop install shadow/shadow-wallpaper
```

A quiet install like these sets everything up too, without windows; the font then arrives in the background.
If the wallpaper ever needs re-applying, open **Shadow Wallpaper** from Start.

**Updates are automatic.** At sign-in, and every 12 hours, Shadow checks this page for a newer release. When there is
one, it downloads it, checks it against the fingerprint GitHub publishes for it, and installs it quietly.
To turn that off, create an empty file named `no-auto-update.txt` in `%LOCALAPPDATA%\Programs\Shadow Wallpaper`.

> **Tip:** for the cleanest look, pair it with [TranslucentTB](https://github.com/TranslucentTB/TranslucentTB), which makes the taskbar see-through:
> `winget install CharlesMilette.TranslucentTB`

## Controls

The wallpaper has three screens: **the clock**, **Now Playing** (when music is playing) and **Launchpad**.
Gestures work on the desktop itself: with no window in the way, or after clicking an empty part of it.

| | Trackpad | Mouse | Keyboard |
|---|---|---|---|
| **Open Launchpad** | Two-finger swipe left | Tilt the scroll wheel sideways | Windows key (opens it over your apps), or F4 on the desktop |
| **Close Launchpad** | Two-finger swipe right | Click outside the apps | Esc |
| **Launchpad pages** | Two-finger swipe left / right | Tilt the scroll wheel, or click the dots | ← → |
| **Clock → Now Playing** | Two-finger swipe right | Scroll down over the desktop | Alt + ↓ |
| **Now Playing → clock** | Two-finger swipe right | Scroll up over the desktop | Alt + ↑ |
| **Play / pause, next, previous** | | The buttons under the cover, or click the cover to play / pause | Your keyboard's media keys |

## What it does

**Wallpaper**
- Stripes that drift with the mouse, ripple when clicked and bounce with whatever is playing.
- A liquid-glass clock and date. Click the clock for a focus timer.

**Launchpad** — see [Controls](#controls) for every way to open it
- All your apps in a grid, sorted by how much you use them. Drag to rearrange, make folders, uninstall.
  An app that's already open is brought to the front instead of started again.
- Just start typing to search: apps, files, folders, photos, settings (including the old Control Panel pages,
  like `lid` for what closing the lid does), the Microsoft Store and the web, with actions for each result
  (open, open file location, run as administrator, pin to Start, ...). Arrow keys and Enter work throughout.
- The search also answers things: maths, currency (`200 aed in inr`), units, world time, weather, `define`,
  Wikipedia (`who was ada lovelace`), translation (`hello in japanese`), timer, stopwatch, battery, media keys.
- Music: `play` + any song, album or playlist plays it in YouTube Music.

**The Windows key** — opens Launchpad right over whatever you're doing (Win + any other key still works as normal)
- It pours up out of the bottom of the screen like the macOS genie, on its own live frosted glass; click outside it to close.
- Hover its bottom-right corner for power: sleep, lock, restart, shut down.
- Want Start back? Open Launchpad on the desktop (F4) and click the faint Windows logo in its bottom-right corner
  (blue = Windows' own Start, soft black = Launchpad). Ctrl + Esc always opens Start.

**Now Playing** — pick a song in the search, or just play one in YouTube Music, Spotify, or YouTube in your browser
- The clock turns into the cover, with time-synced lyrics underneath: YouTube Music's own synced lyrics for
  YouTube Music, [LRCLIB](https://lrclib.net) for everything else.
- Music videos and live performances play as the video itself (muted, in step with the music) in the middle,
  shaped to the video with no black bars. It's the exact video you're playing: taken from YouTube Music, or from the
  address bar for YouTube in a browser.
- Switch a song between **Song** and **Video** in YouTube Music and the wallpaper follows: the cover and lyrics for
  the song, the video on its own for the video.
- The stripes light up in the cover's main colour, or for a video, in the colours at its edges.
- Play / pause / next / previous under the cover. Pause, and the video pauses too.
- Whatever is playing wins: start Spotify while YouTube Music sits paused and the wallpaper switches to Spotify.
  Close the player and it goes back to the clock.

**Optional: your own YouTube Music library** — playlists and likes in the search. You create a free Google OAuth
"Desktop app" client (YouTube Data API v3), save its JSON as `google-client.json` in the app's `helper` folder,
then search `sign in to youtube music`. Your sign-in stays on your PC, encrypted with your Windows account.

## Fonts

The clock and Launchpad use Apple's SF Pro. It is **not** included: after install the app downloads it from
Apple onto your PC (about 220 MB, in the background). Until then, similar Windows fonts are used.

## Privacy

Everything runs on your PC. The helper listens only on `localhost`, protected by a random key made at install.
Network use: lyrics (LRCLIB), currency rates, weather, dictionary/Wikipedia/translation look-ups you type,
YouTube Music search and lyrics, YouTube (video player, preview frames), Apple (font download), GitHub (update checks),
and Google only if you sign in. The installer also downloads Lively Wallpaper (GitHub), 7-Zip (7-zip.org) and, if missing, WebView2 (Microsoft).
To know which video is playing, the helper reads the page address of YouTube Music, or of a browser tab playing YouTube,
through Windows' accessibility interface. That stays on your PC.

## If Windows or a firewall asks

- **"Windows protected your PC"** when you run the installer: click **More info**, then **Run anyway**
  (the installer isn't code-signed yet).
- **A firewall asks about Windows PowerShell**: allow it. Shadow's helper runs in PowerShell. It fetches lyrics, covers,
  music videos and the font from the internet, and listens only on your own PC (`localhost`).
- **Windows asks for permission to install Lively Wallpaper**: click **Yes**. It's the only step that needs it, and it
  also installs the .NET Desktop Runtime and Visual C++ that Lively needs (otherwise each would ask on its own).

## Build from source

Shadow is open source under the [MIT licence](LICENSE) ([third-party notices](THIRD-PARTY-NOTICES.md)).
Contributions are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).

| Folder | What it is |
|---|---|
| `wallpaper/` | The wallpaper itself: a Lively web wallpaper (HTML, JavaScript, WebGL). No build step. |
| `helper/` | The background helper (PowerShell 5.1 with inline C#): Launchpad's apps and search, the Windows key, gestures, music and lyrics, on `localhost` only. |
| `installer/` | `setup.ps1` (sets Shadow up), `update.ps1` (auto-updates), `launcher.cs` (`Shadow Wallpaper.exe`) and the Inno Setup script. |
| `bucket/`, `choco/`, `winget/` | Package manager manifests (Scoop, Chocolatey, winget). |

To build the installer you need [Inno Setup](https://jrsoftware.org/isinfo.php) 6.5 or newer (the C# compiler comes with Windows):

```powershell
powershell -ExecutionPolicy Bypass -File installer\build.ps1
```

It writes `dist\Shadow-Wallpaper-Setup-<version>.exe`. To try changes to the wallpaper without building, copy
`wallpaper\` into Lively's library (`%LOCALAPPDATA%\Lively Wallpaper\Library\wallpapers\ShadowWallpaper`) and run
`Lively.exe setwp --file <that folder>`; helper changes need the helper restarted (open **Shadow Wallpaper** from Start).

## Uninstall

Windows Settings → Apps → Shadow Wallpaper → Uninstall (or `winget uninstall jeetkapiljain5-max.ShadowWallpaper`).
