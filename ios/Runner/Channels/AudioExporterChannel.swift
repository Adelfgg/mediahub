import AVFoundation
import CoreMedia
import Flutter
import Foundation

/// Native M4A audio exporter backed by `AVAssetExportSession`.
/// Supports fast AAC passthrough, trimming, metadata preservation, progress streaming, and cancellation.
final class AudioExporterChannel: NSObject, FlutterStreamHandler {
  private static let methodChannelName = "mediahub/audio_exporter"
  private static let eventChannelName = "mediahub/audio_exporter/progress"
  private static let shared = AudioExporterChannel()

  private var eventSink: FlutterEventSink?
  private var activeSessions: [String: AVAssetExportSession] = [:]
  private var activeTimers: [String: Timer] = [:]
  private let lock = NSLock()

  static func register(with messenger: FlutterBinaryMessenger) {
    let method = FlutterMethodChannel(name: methodChannelName, binaryMessenger: messenger)
    let events = FlutterEventChannel(name: eventChannelName, binaryMessenger: messenger)
    events.setStreamHandler(shared)
    method.setMethodCallHandler { call, result in
      shared.handle(call, result: result)
    }
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    self.eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    return nil
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any] else {
      result(FlutterError(code: "bad_args", message: "Arguments must be a map", details: nil))
      return
    }

    switch call.method {
    case "probe":
      guard let inputPath = args["inputPath"] as? String else {
        result(FlutterError(code: "bad_args", message: "Missing inputPath", details: nil))
        return
      }
      probe(inputPath: inputPath, result: result)

    case "exportM4a":
      guard
        let jobId = args["jobId"] as? String,
        let inputPath = args["inputPath"] as? String,
        let outputPath = args["outputPath"] as? String
      else {
        result(FlutterError(code: "bad_args", message: "Missing export arguments", details: nil))
        return
      }
      let passthrough = (args["passthrough"] as? Bool) ?? false
      let preserveMetadata = (args["preserveMetadata"] as? Bool) ?? true
      let trimStartMs = (args["trimStartMs"] as? NSNumber)?.int64Value
      let trimEndMs = (args["trimEndMs"] as? NSNumber)?.int64Value
      exportM4a(
        jobId: jobId,
        inputPath: inputPath,
        outputPath: outputPath,
        passthrough: passthrough,
        trimStartMs: trimStartMs,
        trimEndMs: trimEndMs,
        preserveMetadata: preserveMetadata,
        result: result
      )

    case "cancel":
      if let jobId = args["jobId"] as? String {
        cancel(jobId: jobId)
      }
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func probe(inputPath: String, result: @escaping FlutterResult) {
    let url = URL(fileURLWithPath: inputPath)
    let asset = AVURLAsset(url: url)
    asset.loadValuesAsynchronously(forKeys: ["duration", "tracks", "commonMetadata"]) {
      var audioCodec: String?
      var sampleRate: Int?
      if let audioTrack = asset.tracks(withMediaType: .audio).first {
        if let descs = audioTrack.formatDescriptions as? [CMFormatDescription],
           let first = descs.first {
          let subType = CMFormatDescriptionGetMediaSubType(first)
          audioCodec = Self.fourCC(subType)
          if let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(first) {
            sampleRate = Int(asbd.pointee.mSampleRate)
          }
        }
      }

      let durationSec = CMTimeGetSeconds(asset.duration)
      let durationMs = durationSec.isFinite && durationSec > 0 ? Int(durationSec * 1000) : 0

      var title: String?
      var artist: String?
      var album: String?
      var hasArtwork = false
      for item in asset.commonMetadata {
        switch item.commonKey {
        case .commonKeyTitle: title = item.stringValue
        case .commonKeyArtist: artist = item.stringValue
        case .commonKeyAlbumName: album = item.stringValue
        case .commonKeyArtwork: hasArtwork = true
        default: break
        }
      }

      DispatchQueue.main.async {
        result([
          "audioCodec": audioCodec ?? NSNull(),
          "durationMs": durationMs,
          "sampleRate": sampleRate ?? NSNull(),
          "hasArtwork": hasArtwork,
          "title": title ?? NSNull(),
          "artist": artist ?? NSNull(),
          "album": album ?? NSNull(),
        ])
      }
    }
  }

  private func exportM4a(
    jobId: String,
    inputPath: String,
    outputPath: String,
    passthrough: Bool,
    trimStartMs: Int64?,
    trimEndMs: Int64?,
    preserveMetadata: Bool,
    result: @escaping FlutterResult
  ) {
    let inputURL = URL(fileURLWithPath: inputPath)
    let outputURL = URL(fileURLWithPath: outputPath)
    try? FileManager.default.removeItem(at: outputURL)

    let sourceAsset = AVURLAsset(url: inputURL)
    guard let audioTrack = sourceAsset.tracks(withMediaType: .audio).first else {
      result(FlutterError(code: "no_audio", message: "No audio track found in video.", details: nil))
      return
    }

    // Build an audio-only composition so video frames are never copied into the .m4a.
    let composition = AVMutableComposition()
    guard let compAudio = composition.addMutableTrack(
      withMediaType: .audio,
      preferredTrackID: kCMPersistentTrackID_Invalid
    ) else {
      result(FlutterError(code: "export_failed", message: "Could not create composition track.", details: nil))
      return
    }

    let fullRange = CMTimeRange(start: .zero, duration: sourceAsset.duration)
    do {
      try compAudio.insertTimeRange(fullRange, of: audioTrack, at: .zero)
    } catch {
      result(FlutterError(code: "export_failed", message: error.localizedDescription, details: nil))
      return
    }

    let preset = passthrough ? AVAssetExportPresetPassthrough : AVAssetExportPresetAppleM4A
    guard let session = AVAssetExportSession(asset: composition, presetName: preset) else {
      result(FlutterError(code: "export_failed", message: "Failed to initialize AVAssetExportSession.", details: nil))
      return
    }

    session.outputURL = outputURL
    session.outputFileType = .m4a
    session.shouldOptimizeForNetworkUse = true

    if preserveMetadata {
      session.metadata = sourceAsset.commonMetadata
    }

    if trimStartMs != nil || trimEndMs != nil {
      let totalSec = CMTimeGetSeconds(sourceAsset.duration)
      let startSec = max(0.0, Double(trimStartMs ?? 0) / 1000.0)
      let endSec = trimEndMs != nil ? min(totalSec, Double(trimEndMs!) / 1000.0) : totalSec
      if endSec > startSec {
        let start = CMTime(seconds: startSec, preferredTimescale: 600)
        let dur = CMTime(seconds: endSec - startSec, preferredTimescale: 600)
        session.timeRange = CMTimeRange(start: start, duration: dur)
      }
    }

    lock.lock()
    activeSessions[jobId] = session
    lock.unlock()

    DispatchQueue.main.async {
      let timer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { [weak self, weak session] _ in
        guard let self = self, let session = session else { return }
        self.eventSink?(["jobId": jobId, "progress": Double(session.progress)])
      }
      self.lock.lock()
      self.activeTimers[jobId] = timer
      self.lock.unlock()
    }

    session.exportAsynchronously { [weak self] in
      guard let self = self else { return }
      self.cleanup(jobId: jobId)
      DispatchQueue.main.async {
        switch session.status {
        case .completed:
          self.eventSink?(["jobId": jobId, "progress": 1.0])
          result(outputPath)
        case .cancelled:
          try? FileManager.default.removeItem(at: outputURL)
          result(FlutterError(code: "cancelled", message: "Export cancelled", details: nil))
        case .failed:
          try? FileManager.default.removeItem(at: outputURL)
          result(FlutterError(
            code: "export_failed",
            message: session.error?.localizedDescription ?? "Unknown export error",
            details: nil
          ))
        default:
          result(FlutterError(code: "export_failed", message: "Unexpected export status", details: nil))
        }
      }
    }
  }

  private func cancel(jobId: String) {
    lock.lock()
    let session = activeSessions[jobId]
    lock.unlock()
    session?.cancelExport()
    cleanup(jobId: jobId)
  }

  private func cleanup(jobId: String) {
    lock.lock()
    let timer = activeTimers.removeValue(forKey: jobId)
    activeSessions.removeValue(forKey: jobId)
    lock.unlock()
    DispatchQueue.main.async {
      timer?.invalidate()
    }
  }

  private static func fourCC(_ code: FourCharCode) -> String {
    let bytes: [UInt8] = [
      UInt8((code >> 24) & 0xFF),
      UInt8((code >> 16) & 0xFF),
      UInt8((code >> 8) & 0xFF),
      UInt8(code & 0xFF),
    ]
    return String(bytes: bytes, encoding: .ascii)?.trimmingCharacters(in: .whitespaces) ?? ""
  }
}
