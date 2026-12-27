import AVFoundation
import AVKit
import Flutter
import Foundation
import UIKit

/// Native `AVPlayerViewController` fallback used when the user taps Picture-in-Picture
/// on AVPlayer-compatible media (`.mp4`, `.mov`, `.m4v`, HLS `.m3u8`).
final class NativePlayerChannel: NSObject, AVPlayerViewControllerDelegate {
  private static let channelName = "mediahub/native_player"
  private static let shared = NativePlayerChannel()

  private var pendingResult: FlutterResult?
  private weak var playerVC: AVPlayerViewController?
  private var player: AVPlayer?
  private var isInPip = false

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      shared.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "presentPipPlayer",
          let args = call.arguments as? [String: Any],
          let uriStr = args["uri"] as? String,
          let url = URL(string: uriStr) else {
      result(FlutterMethodNotImplemented)
      return
    }

    let headers = (args["headers"] as? [String: String]) ?? [:]
    let positionMs = (args["positionMs"] as? NSNumber)?.doubleValue ?? 0
    let rate = (args["rate"] as? NSNumber)?.floatValue ?? 1.0
    let isLive = (args["isLive"] as? Bool) ?? false

    DispatchQueue.main.async {
      self.present(url: url, headers: headers, positionMs: positionMs, rate: rate, isLive: isLive, result: result)
    }
  }

  private func present(
    url: URL,
    headers: [String: String],
    positionMs: Double,
    rate: Float,
    isLive: Bool,
    result: @escaping FlutterResult
  ) {
    guard let root = Self.topViewController() else {
      result(FlutterError(code: "no_vc", message: "Could not find root view controller", details: nil))
      return
    }

    pendingResult = result

    var options: [String: Any] = [:]
    if !headers.isEmpty {
      options["AVURLAssetHTTPHeaderFieldsKey"] = headers
    }
    let asset = AVURLAsset(url: url, options: options)
    let item = AVPlayerItem(asset: asset)
    let avPlayer = AVPlayer(playerItem: item)
    avPlayer.allowsExternalPlayback = true

    if !isLive && positionMs > 0 {
      let target = CMTime(seconds: positionMs / 1000.0, preferredTimescale: 600)
      avPlayer.seek(to: target)
    }

    let vc = _TrackableAVPlayerVC()
    vc.player = avPlayer
    vc.delegate = self
    vc.allowsPictureInPicturePlayback = true
    vc.canStartPictureInPictureAutomaticallyFromInline = true
    isInPip = false
    vc.onDismiss = { [weak self] in
      guard let self = self, !self.isInPip else { return }
      self.finishAndReport()
    }

    self.player = avPlayer
    self.playerVC = vc

    root.present(vc, animated: true) {
      avPlayer.playImmediately(atRate: rate)
    }
  }

  func playerViewControllerWillStartPictureInPicture(_ playerViewController: AVPlayerViewController) {
    isInPip = true
  }

  func playerViewControllerDidStopPictureInPicture(_ playerViewController: AVPlayerViewController) {
    isInPip = false
    if playerViewController.presentingViewController == nil {
      finishAndReport()
    }
  }

  func playerViewController(
    _ playerViewController: AVPlayerViewController,
    restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void
  ) {
    guard let root = Self.topViewController() else {
      completionHandler(false)
      return
    }
    if playerViewController.presentingViewController == nil {
      root.present(playerViewController, animated: true) {
        completionHandler(true)
      }
    } else {
      completionHandler(true)
    }
  }

  private func finishAndReport() {
    guard let result = pendingResult else { return }
    pendingResult = nil
    isInPip = false
    let posSec = player.map { CMTimeGetSeconds($0.currentTime()) } ?? 0
    let posMs = posSec.isFinite && posSec > 0 ? Int(posSec * 1000) : 0
    let wasPlaying = (player?.rate ?? 0) > 0
    player?.pause()
    player = nil
    playerVC = nil
    result([
      "positionMs": posMs,
      "wasPlaying": wasPlaying,
    ])
  }

  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let keyWindow = scenes.flatMap(\.windows).first(where: \.isKeyWindow) ?? scenes.first?.windows.first
    var top = keyWindow?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}

private final class _TrackableAVPlayerVC: AVPlayerViewController {
  var onDismiss: (() -> Void)?

  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    if isBeingDismissed {
      onDismiss?()
    }
  }
}
