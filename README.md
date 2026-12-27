# MediaHub (iOS / Flutter)

A personal-use Flutter iOS media hub designed to be built on a cloud macOS runner and sideloaded with a **free Apple ID** (Sideloadly or AltStore).

## Features
- **Videos**: All iPhone Photos videos (with limited-access picker), album grouping, search, sort (date/name/size/duration), iCloud download progress, Files app import, multi-select batch convert.
- **Video → Audio Converter**:
  - Formats: **M4A (AAC)**, **MP3**, **WAV**, **AAC**, **FLAC**, **OPUS**
  - Bitrates: 96 / 128 / 192 / 256 / 320 kbps · Sample rates: 44.1 / 48 kHz
  - Instant **AAC stream copy** (no re-encode when source is already AAC)
  - Engines: Native Swift `AVAssetExportSession` (fast M4A) + `ffmpeg_kit_flutter_new_audio` (FFmpeg 9.1 audio-only variant)
  - Optional trim, editable output filename, metadata preservation, batch queue, progress & cancel
  - Saved directly to **Files → On My iPhone → MediaHub → Converted**
- **Audio**:
  - **My Audio**: converted & imported files (rename, delete, share, sort, search)
  - **Music Library**: Swift `MPMediaQuery` bridge (Songs / Albums / Artists / Playlists); DRM & cloud-only Apple Music tracks safely marked **Unavailable**
  - **Player**: `just_audio` + `audio_service` with background playback, Lock Screen / Control Center controls, artwork, queue reordering, shuffle, repeat, speed, sleep timer, persistent mini-player
- **Streams / IPTV**:
  - Direct URL (`.m3u8`, `.ts`, `.mp4`, `.mkv`, etc.) with custom `User-Agent` / `Referer` and history
  - M3U / M3U8 playlists (URL or local `.m3u` import) parsed in a background isolate with indexed SQLite storage (smooth with 10,000+ channels), `#EXTINF`, `#EXTGRP`, `#EXTVLCOPT`, and pipe headers
  - Xtream Codes login (multiple accounts stored securely in iOS Keychain) with Live TV, Movies (VOD), Series/Seasons/Episodes, account status & expiry
- **Video Player**:
  - `media_kit` (`libmpv`) main engine + Swift `AVPlayerViewController` **native Picture-in-Picture** fallback for MP4/MOV/M4V/HLS (`.m3u8`)
  - Background audio, audio & subtitle track selector, external `.srt/.vtt` import, playback speed (0.25x–3x), aspect ratios, rotation lock, resume playback, live auto-reconnect, gestures (horizontal seek, left vertical brightness, right vertical volume, double-tap ±10s, pinch zoom/fill)
- **UI**: Material 3 (dark default / light / system), full English + **Arabic (RTL)** localization, haptics, storage stats & cache cleaner, in-app log viewer.

---

## Changing the Bundle Identifier (Optional)
Default: `com.myname.mediahub`

Before pushing, replace `com.myname.mediahub` inside `ios/Runner.xcodeproj/project.pbxproj` if you want a unique ID (Sideloadly/AltStore can also change it automatically during signing).

---

## Building `MediaHub.ipa` on Windows (No Mac Required)

### Option A: GitHub Actions (Free)
1. Unzip `MediaHub-iOS-Flutter.zip` to a folder on Windows (e.g. `C:\dev\mediahub`).
2. Create a new repository on [GitHub](https://github.com/new) (public or private).
3. Open PowerShell inside the `mediahub` folder and run:
   ```powershell
   git init
   git add .
   git commit -m "Initial MediaHub commit"
   git branch -M main
   git remote add origin https://github.com/<YOUR_USER>/<YOUR_REPO>.git
   git push -u origin main
   ```
4. Open your repo on GitHub → **Actions** tab → **Build Unsigned iOS IPA** (runs automatically on push, or click **Run workflow**).
5. When it turns green (~8–15 min), click the workflow run and download **`MediaHub-unsigned-ipa`** from **Artifacts**.
6. Extract the zip to get **`MediaHub.ipa`**.

### Option B: Codemagic (Alternative)
1. Sign in to [codemagic.io](https://codemagic.io) with your GitHub account.
2. Add your repository — Codemagic automatically detects `codemagic.yaml`.
3. Run the **MediaHub Unsigned iOS IPA** workflow and download `MediaHub.ipa` from the build artifacts.

---

## Installing on iPhone (Free Apple ID)

### Using Sideloadly (Windows)
1. Install **iTunes** (non-Microsoft Store version) and **iCloud for Windows** (or Apple Devices driver).
2. Download **Sideloadly** from [sideloadly.io](https://sideloadly.io).
3. Connect your iPhone via USB and tap **Trust** on the iPhone.
4. Drag `MediaHub.ipa` into Sideloadly, enter your Apple ID email, click **Start**, and complete 2FA if prompted.

### Using AltStore (Windows)
1. Install **AltServer** on Windows and install **AltStore** onto your iPhone.
2. Copy `MediaHub.ipa` to your iPhone (Files app / AirDrop / Google Drive).
3. Open **AltStore → My Apps → `+`** and select `MediaHub.ipa`.

### First Launch: Trust Developer Profile
On your iPhone:
1. Go to **Settings → General → VPN & Device Management**.
2. Under **Developer App**, tap your Apple ID email → **Trust**.
3. On iOS 16+, also enable **Settings → Privacy & Security → Developer Mode** (requires a quick restart).

### Re-signing Every 7 Days
- With a **free Apple ID**, Apple revokes sideloaded app certificates after **7 days** (maximum 3 active sideloaded apps per iPhone).
- To refresh:
  - **AltStore**: Open AltStore over the same Wi-Fi as your PC running AltServer and tap **Refresh All** (keeps all app data!).
  - **Sideloadly**: Re-run Sideloadly with the same Apple ID and `MediaHub.ipa` **without deleting the app first** (keeps all converted audio, playlists, and accounts!).

---

## Known iOS Limitations (Honest Notes)
- **DRM / Apple Music cloud songs**: Third-party apps cannot play or convert DRM-protected Apple Music tracks or non-downloaded cloud items. MediaHub marks them as **Unavailable** safely instead of crashing.
- **Folder scanning**: iOS sandboxing prevents scanning arbitrary folders outside Photos, Music, and files explicitly imported/opened into MediaHub.
- **Picture-in-Picture (PiP)**: Apple's native iOS PiP requires `AVPlayer`. MP4, MOV, M4V, and HLS (`.m3u8`) support native PiP via MediaHub's `AVPlayerViewController` fallback. Raw `.ts` / `.mkv` IPTV streams play via `libmpv` without native PiP.
- **iCloud-only Photos videos**: Must finish downloading from iCloud before playback or conversion.
- **Open in MediaHub**: Uses `CFBundleDocumentTypes` (works with a free Apple ID). Share Extensions requiring App Groups are intentionally omitted because App Groups need a paid Apple Developer account.
