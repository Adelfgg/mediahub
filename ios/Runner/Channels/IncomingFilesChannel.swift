import Flutter
import Foundation

/// Receives files sent to MediaHub via "Open in MediaHub" / Files app (`CFBundleDocumentTypes`).
/// Copies security-scoped URLs into a temp inbox directory and delivers local paths to Dart.
final class IncomingFilesChannel {
  static let shared = IncomingFilesChannel()
  private static let channelName = "mediahub/incoming_files"

  private var channel: FlutterMethodChannel?
  private var pendingPaths: [String] = []
  private var dartReady = false

  private init() {}

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      if call.method == "getPendingFiles" {
        self.dartReady = true
        let files = self.pendingPaths
        self.pendingPaths.removeAll()
        result(files)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }

  func handleIncomingURLs(_ urls: [URL]) {
    let fm = FileManager.default
    let inbox = fm.temporaryDirectory.appendingPathComponent("MediaHubInbox", isDirectory: true)
    try? fm.createDirectory(at: inbox, withIntermediateDirectories: true)

    var copiedPaths: [String] = []
    for url in urls {
      let needsScope = url.startAccessingSecurityScopedResource()
      defer {
        if needsScope { url.stopAccessingSecurityScopedResource() }
      }

      let destination = uniqueURL(in: inbox, fileName: url.lastPathComponent)
      do {
        if fm.fileExists(atPath: destination.path) {
          try fm.removeItem(at: destination)
        }
        try fm.copyItem(at: url, to: destination)
        copiedPaths.append(destination.path)
      } catch {
        NSLog("MediaHub: Failed to copy incoming file \(url.lastPathComponent): \(error)")
      }
    }

    guard !copiedPaths.isEmpty else { return }
    DispatchQueue.main.async {
      if self.dartReady, let channel = self.channel {
        channel.invokeMethod("onFiles", arguments: copiedPaths)
      } else {
        self.pendingPaths.append(contentsOf: copiedPaths)
      }
    }
  }

  private func uniqueURL(in directory: URL, fileName: String) -> URL {
    let fm = FileManager.default
    let safeName = fileName.isEmpty ? "file" : fileName
    var candidate = directory.appendingPathComponent(safeName)
    let stem = candidate.deletingPathExtension().lastPathComponent
    let ext = candidate.pathExtension
    var index = 1
    while fm.fileExists(atPath: candidate.path) {
      let nextName = ext.isEmpty ? "\(stem) (\(index))" : "\(stem) (\(index)).\(ext)"
      candidate = directory.appendingPathComponent(nextName)
      index += 1
    }
    return candidate
  }
}
