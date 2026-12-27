import Flutter
import Foundation
import MediaPlayer
import UIKit

final class MusicLibraryChannel {
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "com.mediahub/music_library",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "requestAuthorization":
      let status = MPMediaLibrary.authorizationStatus()
      if status == .authorized {
        result(true)
        return
      }
      MPMediaLibrary.requestAuthorization { newStatus in
        DispatchQueue.main.async {
          result(newStatus == .authorized)
        }
      }

    case "getSongs":
      DispatchQueue.global(qos: .userInitiated).async {
        let query = MPMediaQuery.songs()
        let items = query.items ?? []
        var payload: [[String: Any]] = []
        payload.reserveCapacity(items.count)

        for item in items {
          // Apple Music cloud or FairPlay DRM tracks return nil assetURL or hasProtectedAsset == true.
          // Flag them cleanly so Dart displays "Unavailable (DRM / Cloud)" instead of crashing.
          let assetUrlString = item.assetURL?.absoluteString
          let isAvailable = (assetUrlString != nil) && !item.isCloudItem && !item.hasProtectedAsset

          var dict: [String: Any] = [
            "id": String(item.persistentID),
            "title": item.title ?? "Unknown Track",
            "artist": item.artist ?? "Unknown Artist",
            "album": item.albumTitle ?? "Unknown Album",
            "durationSec": item.playbackDuration,
            "isAvailable": isAvailable,
          ]
          if let assetUrlString = assetUrlString, isAvailable {
            dict["assetUrl"] = assetUrlString
          }
          if let artwork = item.artwork?.image(at: CGSize(width: 120, height: 120)),
             let pngData = artwork.pngData() {
            dict["artwork"] = FlutterStandardTypedData(bytes: pngData)
          }
          payload.append(dict)
        }

        DispatchQueue.main.async {
          result(payload)
        }
      }

    case "getPlaylists":
      DispatchQueue.global(qos: .userInitiated).async {
        let query = MPMediaQuery.playlists()
        let collections = query.collections ?? []
        let payload: [[String: Any]] = collections.compactMap { collection in
          guard let playlist = collection as? MPMediaPlaylist else { return nil }
          let songIds = playlist.items.map { String($0.persistentID) }
          return [
            "id": String(playlist.persistentID),
            "name": playlist.name ?? "Playlist",
            "songCount": songIds.count,
            "songIds": songIds,
          ]
        }
        DispatchQueue.main.async {
          result(payload)
        }
      }

    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
