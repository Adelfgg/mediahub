import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var audioConverterChannel: AudioConverterChannel?
  private var musicLibraryChannel: MusicLibraryChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    configureAudioSession()
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let messenger = controller.binaryMessenger

      audioConverterChannel = AudioConverterChannel(messenger: messenger)
      musicLibraryChannel = MusicLibraryChannel(messenger: messenger)

      let pipFactory = NativePipPlayerFactory(messenger: messenger)
      if let registrar = self.registrar(forPlugin: "NativePipPlayerPlugin") {
        registrar.register(pipFactory, withId: "com.mediahub/native_pip_player")
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func configureAudioSession() {
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(
        .playback,
        mode: .moviePlayback,
        options: [.allowAirPlay, .allowBluetoothA2DP]
      )
      try session.setActive(true)
    } catch {
      NSLog("MediaHub AVAudioSession configuration failed: \(error.localizedDescription)")
    }
  }

  /// Copies files opened via iOS "Open in MediaHub" into Documents/ImportedVideos or ImportedAudio.
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    let accessed = url.startAccessingSecurityScopedResource()
    defer {
      if accessed { url.stopAccessingSecurityScopedResource() }
    }

    let ext = url.pathExtension.lowercased()
    let audioExts: Set<String> = ["mp3", "m4a", "wav", "aac", "flac", "opus", "ogg"]
    let videoExts: Set<String> = ["mp4", "mov", "m4v", "mkv", "ts", "avi", "webm"]

    let subfolder: String?
    if audioExts.contains(ext) {
      subfolder = "ImportedAudio"
    } else if videoExts.contains(ext) {
      subfolder = "ImportedVideos"
    } else {
      subfolder = nil
    }

    if let folder = subfolder,
       let docsUrl = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
      let targetDir = docsUrl.appendingPathComponent(folder, isDirectory: true)
      try? FileManager.default.createDirectory(at: targetDir, withIntermediateDirectories: true)
      let destination = targetDir.appendingPathComponent(url.lastPathComponent)
      if FileManager.default.fileExists(atPath: destination.path) {
        try? FileManager.default.removeItem(at: destination)
      }
      try? FileManager.default.copyItem(at: url, to: destination)
    }

    return super.application(app, open: url, options: options)
  }
}
