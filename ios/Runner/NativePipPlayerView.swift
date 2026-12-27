import AVFoundation
import AVKit
import Flutter
import UIKit

final class NativePipPlayerFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return NativePipPlayerView(
      frame: frame,
      viewId: viewId,
      args: args as? [String: Any],
      messenger: messenger
    )
  }
}

final class NativePipPlayerView: NSObject, FlutterPlatformView, AVPictureInPictureControllerDelegate {
  private let containerView: PlayerLayerContainerView
  private let player: AVPlayer
  private var pipController: AVPictureInPictureController?
  private let channel: FlutterMethodChannel

  init(
    frame: CGRect,
    viewId: Int64,
    args: [String: Any]?,
    messenger: FlutterBinaryMessenger
  ) {
    let uriString = (args?["uri"] as? String) ?? ""
    let isLocal = (args?["isLocalFile"] as? Bool) ?? false
    let headers = (args?["headers"] as? [String: String]) ?? [:]
    let startMs = (args?["startMs"] as? Int64) ?? 0

    let url: URL = isLocal
      ? URL(fileURLWithPath: uriString)
      : (URL(string: uriString) ?? URL(fileURLWithPath: uriString))

    let options: [String: Any]? = headers.isEmpty
      ? nil
      : ["AVURLAssetHTTPHeaderFieldsKey": headers]

    let asset = AVURLAsset(url: url, options: options)
    let item = AVPlayerItem(asset: asset)
    player = AVPlayer(playerItem: item)
    player.allowsExternalPlayback = true

    containerView = PlayerLayerContainerView(frame: frame)
    containerView.backgroundColor = .black
    containerView.playerLayer.player = player
    containerView.playerLayer.videoGravity = .resizeAspect

    channel = FlutterMethodChannel(
      name: "com.mediahub/native_pip_\(viewId)",
      binaryMessenger: messenger
    )

    super.init()

    if AVPictureInPictureController.isPictureInPictureSupported() {
      pipController = AVPictureInPictureController(playerLayer: containerView.playerLayer)
      pipController?.delegate = self
      if #available(iOS 14.2, *) {
        pipController?.canStartPictureInPictureAutomaticallyFromInline = true
      }
    }

    if startMs > 0 {
      player.seek(to: CMTime(value: startMs, timescale: 1000))
    }
    player.play()

    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  func view() -> UIView {
    return containerView
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "startPip":
      if let pip = pipController, pip.isPictureInPicturePossible {
        pip.startPictureInPicture()
      }
      result(nil)
    case "stopPip":
      pipController?.stopPictureInPicture()
      result(nil)
    case "play":
      player.play()
      result(nil)
    case "pause":
      player.pause()
      result(nil)
    case "seekTo":
      if let args = call.arguments as? [String: Any],
         let ms = args["positionMs"] as? Int64 {
        player.seek(to: CMTime(value: ms, timescale: 1000))
      }
      result(nil)
    case "setRate":
      if let args = call.arguments as? [String: Any],
         let rate = args["rate"] as? Double {
        player.rate = Float(rate)
      }
      result(nil)
    case "getPositionMs":
      let seconds = CMTimeGetSeconds(player.currentTime())
      let ms = seconds.isFinite ? Int64(seconds * 1000.0) : 0
      result(ms)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  deinit {
    player.pause()
    pipController?.delegate = nil
    channel.setMethodCallHandler(nil)
  }
}

private final class PlayerLayerContainerView: UIView {
  override static var layerClass: AnyClass {
    return AVPlayerLayer.self
  }

  var playerLayer: AVPlayerLayer {
    return layer as! AVPlayerLayer
  }
}
