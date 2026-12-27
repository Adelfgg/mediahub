# MediaHub (Flutter + iOS Sideload Edition)

Personal iOS media hub combining local Photos videos, native/FFmpeg video-to-audio conversion, local + Apple Music library audio playback, and M3U/Xtream IPTV streaming with `media_kit` + native `AVPlayer` Picture-in-Picture fallback.

## Maintained Package Choices

- **`ffmpeg_kit_flutter_new_audio`**: Replaces the archived `arthenica/ffmpeg_kit_flutter` (discontinued in 2025). Uses the slim audio-only build for MP3, WAV, FLAC, OPUS, and stream copy while native `AVAssetExportSession` handles fast M4A conversion.
- **`sqflite`**: Uses native iOS `libsqlite3` directly with indexed batch transactions for 10,000+ IPTV channels and zero `build_runner` codegen overhead.
- **`media_kit` + native `AVPlayer` PiP view**: `media_kit` (libmpv) handles raw `.ts`, `.mkv`, custom HTTP headers, and IPTV streams that AVPlayer rejects; when the user triggers PiP on HLS (`.m3u8`) or MP4/MOV content, MediaHub hands off cleanly to a native Swift `AVPlayerLayer` + `AVPictureInPictureController` view.
- **Native Swift `MPMediaQuery` channel**: Avoids unmaintained third-party iOS music query plugins and explicitly flags DRM/iCloud-only Apple Music tracks as unavailable instead of crashing.

## Windows-to-iPhone Build & Sideload Guide (No Mac Required)

1. **Unzip & Initialize Git on Windows**
   - Extract `MediaHub-Flutter-iOS.zip` to `C:\dev\mediahub`.
   - Open PowerShell inside the folder:
     ```powershell
     git init
     git branch -M main
     git add .
     git commit -m "Initial MediaHub iOS project"
     ```
2. **Push to GitHub**
   - Create a private repository on GitHub (e.g. `mediahub-ios`).
   - Run:
     ```powershell
     git remote add origin https://github.com/<your-username>/mediahub-ios.git
     git push -u origin main
     ```
3. **Run the macOS GitHub Actions Workflow**
   - Open your GitHub repo → **Actions** tab → **Build Unsigned iOS IPA (MediaHub)** → **Run workflow**.
   - Optionally enter a unique Bundle ID such as `com.yourname.mediahub` (or leave the default).
    - Wait ~6–10 minutes for `macos-latest` to run `configure_ios_project.rb`, `flutter gen-l10n`, `pod install`, `flutter build ios --release --no-codesign`, and package `MediaHub.ipa`.
4. **Download `MediaHub.ipa`**
   - Open the completed workflow run → **Artifacts** → download **`MediaHub-iOS-Unsigned-IPA`** and unzip `MediaHub.ipa`.
5. **Install via Sideloadly (Recommended on Windows) or AltStore**
   - **Sideloadly**: Connect iPhone via USB → open Sideloadly → drag `MediaHub.ipa` into the IPA slot → enter your free Apple ID → click **Start**.
   - **AltStore**: Install AltServer on Windows → connect iPhone → install AltStore → transfer `MediaHub.ipa` to iPhone Files → open in AltStore to sign & install.
6. **Trust Your Free Developer Certificate on iPhone**
   - On iPhone open **Settings → General → VPN & Device Management** → tap your Apple ID under **Developer App** → tap **Trust**.
   - On iOS 16+, also enable **Settings → Privacy & Security → Developer Mode** and reboot if prompted.
7. **Re-Sign Every 7 Days**
   - Free Apple ID profiles expire after 7 days. Re-run Sideloadly (or enable Sideloadly Wi-Fi auto-refresh / AltStore background refresh over the same Wi-Fi) without deleting the app so all converted audio, playlists, and SQLite database records stay intact.

### Alternative Cloud Builder: Codemagic
Connect the same GitHub repository in **codemagic.yaml** mode on [codemagic.io](https://codemagic.io) (500 free macOS M2 minutes/month). Select the `ios-unsigned-sideload` workflow and download `build/MediaHub.ipa` from the build artifacts.

## Honest iOS Limitations

- **DRM & Apple Music Cloud Tracks**: Songs streamed via Apple Music subscription or protected by FairPlay DRM have `assetURL == nil` in `MPMediaQuery`. iOS strictly blocks playback/export outside the Apple Music app; MediaHub marks them as **Unavailable (DRM/Cloud)** rather than crashing.
- **Sandboxed File System**: iOS does not allow scanning arbitrary folders outside the Photos library, Music library, and files explicitly imported via the iOS Files picker or shared via "Open in MediaHub". Converted audio is written to `Documents/Converted` and exposed in the iOS Files app via `UIFileSharingEnabled`.
- **Picture-in-Picture (PiP) Codec Boundary**: Native iOS PiP requires `AVPlayerLayer`. HLS (`.m3u8`) and MP4/MOV/M4V files support full system PiP via the Swift fallback player; raw MPEG-TS (`.ts`) and Matroska (`.mkv`) play via `media_kit` (libmpv) with background audio enabled, but cannot enter native iOS PiP without transmuxing.
- **Free Apple ID Limits**: Maximum 3 active sideloaded apps per device, 7-day certificate expiry, and no Push Notifications / iCloud Containers / App Groups.
