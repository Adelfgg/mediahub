import AVFoundation
import Flutter
import Foundation

final class AudioConverterChannel: NSObject, FlutterStreamHandler {
  private let methodChannel: FlutterMethodChannel
  private let eventChannel: FlutterEventChannel
  private var eventSink: FlutterEventSink?
  private var activeSessions: [String: AVAssetExportSession] = [:]
  private var activeTimers: [String: Timer] = [:]

  init(messenger: FlutterBinaryMessenger) {
    methodChannel = FlutterMethodChannel(
      name: "com.mediahub/audio_converter",
      binaryMessenger: messenger
    )
    eventChannel = FlutterEventChannel(
      name: "com.mediahub/audio_converter/progress",
      binaryMessenger: messenger
    )
    super.init()

    eventChannel.setStreamHandler(self)
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    self.eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    return nil
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "exportM4a":
      guard let args = call.arguments as? [String: Any],
            let jobId = args["jobId"] as? String,
            let inputPath = args["inputPath"] as? String,
            let outputPath = args["outputPath"] as? String
      else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing export parameters", details: nil))
        return
      }
      let copyStream = (args["copyStream"] as? Bool) ?? false
      let startMs = args["startMs"] as? Int64
      let endMs = args["endMs"] as? Int64
      exportM4a(
        jobId: jobId,
        inputPath: inputPath,
        outputPath: outputPath,
        copyStream: copyStream,
        startMs: startMs,
        endMs: endMs,
        result: result
      )

    case "cancelExport":
      if let args = call.arguments as? [String: Any],
         let jobId = args["jobId"] as? String {
        activeTimers[jobId]?.invalidate()
        activeTimers.removeValue(forKey: jobId)
        activeSessions[jobId]?.cancelExport()
        activeSessions.removeValue(forKey: jobId)
      }
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func exportM4a(
    jobId: String,
    inputPath: String,
    outputPath: String,
    copyStream: Bool,
    startMs: Int64?,
    endMs: Int64?,
    result: @escaping FlutterResult
  ) {
    let inputUrl = URL(fileURLWithPath: inputPath)
    let outputUrl = URL(fileURLWithPath: outputPath)
    if FileManager.default.fileExists(atPath: outputUrl.path) {
      try? FileManager.default.removeItem(at: outputUrl)
    }

    let asset = AVURLAsset(url: inputUrl)
    let composition = AVMutableComposition()

    guard let sourceAudioTrack = asset.tracks(withMediaType: .audio).first else {
      result(FlutterError(code: "NO_AUDIO_TRACK", message: "Source video has no audio track.", details: nil))
      return
    }

    guard let compAudioTrack = composition.addMutableTrack(
      withMediaType: .audio,
      preferredTrackID: kCMPersistentTrackID_Invalid
    ) else {
      result(FlutterError(code: "COMPOSITION_ERROR", message: "Could not allocate audio track.", details: nil))
      return
    }

    let fullDuration = asset.duration
    let startTime = startMs != nil ? CMTime(value: startMs!, timescale: 1000) : .zero
    let endTime = endMs != nil ? CMTime(value: endMs!, timescale: 1000) : fullDuration
    let clampedEnd = CMTimeMinimum(endTime, fullDuration)
    let rangeDuration = CMTimeSubtract(clampedEnd, startTime)

    do {
      try compAudioTrack.insertTimeRange(
        CMTimeRange(start: startTime, duration: rangeDuration),
        of: sourceAudioTrack,
        at: .zero
      )
    } catch {
      result(FlutterError(code: "TRIM_ERROR", message: error.localizedDescription, details: nil))
      return
    }

    let preset = copyStream ? AVAssetExportPresetPassthrough : AVAssetExportPresetAppleM4A
    guard let exporter = AVAssetExportSession(asset: composition, presetName: preset) else {
      result(FlutterError(code: "EXPORTER_INIT_FAILED", message: "Unsupported AVAssetExportSession preset.", details: nil))
      return
    }

    exporter.outputURL = outputUrl
    exporter.outputFileType = .m4a
    exporter.shouldOptimizeForNetworkUse = true
    exporter.metadata = asset.commonMetadata

    activeSessions[jobId] = exporter

    DispatchQueue.main.async { [weak self] in
      let timer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { [weak self, weak exporter] _ in
        guard let exporter = exporter else { return }
        self?.eventSink?(["jobId": jobId, "progress": Double(exporter.progress)])
      }
      self?.activeTimers[jobId] = timer
    }

    exporter.exportAsynchronously { [weak self] in
      DispatchQueue.main.async {
        self?.activeTimers[jobId]?.invalidate()
        self?.activeTimers.removeValue(forKey: jobId)
        self?.activeSessions.removeValue(forKey: jobId)

        switch exporter.status {
        case .completed:
          self?.eventSink?(["jobId": jobId, "progress": 1.0])
          result(outputUrl.path)
        case .cancelled:
          try? FileManager.default.removeItem(at: outputUrl)
          result(FlutterError(code: "CANCELLED", message: "Export cancelled", details: nil))
        default:
          try? FileManager.default.removeItem(at: outputUrl)
          result(
            FlutterError(
              code: "EXPORT_FAILED",
              message: exporter.error?.localizedDescription ?? "Unknown AVAssetExportSession error",
              details: nil
            )
          )
        }
      }
    }
  }
}
