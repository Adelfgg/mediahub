import Flutter
import Foundation
import MediaPlayer
import UIKit

/// Exposes the iPhone Music library (`MPMediaQuery`) to Dart.
/// Safely marks DRM-protected or Apple Music cloud-only items (`assetURL == nil`) as unavailable
/// instead of crashing or failing silently.
final class MusicLibraryChannel {
  private static let channelName = "mediahub/music_library"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      handle(call, result: result)
    }
  }

  private static func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let status = MPMediaLibrary.authorizationStatus()
    guard status == .authorized else {
      result(FlutterError(
        code: "permission_denied",
        message: "Media library permission is not granted.",
        details: nil
      ))
      return
    }

    let args = call.arguments as? [String: Any]

    DispatchQueue.global(qos: .userInitiated).async {
      switch call.method {
      case "getSongs":
        let songs = fetchSongs(
          albumId: args?["albumId"] as? String,
          artistId: args?["artistId"] as? String,
          playlistId: args?["playlistId"] as? String
        )
        DispatchQueue.main.async { result(songs) }

      case "getAlbums":
        let albums = fetchAlbums()
        DispatchQueue.main.async { result(albums) }

      case "getArtists":
        let artists = fetchArtists()
        DispatchQueue.main.async { result(artists) }

      case "getPlaylists":
        let playlists = fetchPlaylists()
        DispatchQueue.main.async { result(playlists) }

      case "getArtwork":
        guard let persistentIdStr = args?["persistentId"] as? String,
              let pid = UInt64(persistentIdStr) else {
          DispatchQueue.main.async { result(nil) }
          return
        }
        let data = fetchArtwork(persistentId: pid)
        DispatchQueue.main.async {
          result(data.map { FlutterStandardTypedData(bytes: $0) })
        }

      default:
        DispatchQueue.main.async { result(FlutterMethodNotImplemented) }
      }
    }
  }

  private static func fetchSongs(albumId: String?, artistId: String?, playlistId: String?) -> [[String: Any]] {
    let query = MPMediaQuery.songs()
    if let albumId = albumId, let pid = UInt64(albumId) {
      query.addFilterPredicate(MPMediaPropertyPredicate(
        value: NSNumber(value: pid),
        forProperty: MPMediaItemPropertyAlbumPersistentID
      ))
    }
    if let artistId = artistId, let pid = UInt64(artistId) {
      query.addFilterPredicate(MPMediaPropertyPredicate(
        value: NSNumber(value: pid),
        forProperty: MPMediaItemPropertyArtistPersistentID
      ))
    }

    let items: [MPMediaItem]
    if let playlistId = playlistId, let pid = UInt64(playlistId) {
      let plQuery = MPMediaQuery.playlists()
      plQuery.addFilterPredicate(MPMediaPropertyPredicate(
        value: NSNumber(value: pid),
        forProperty: MPMediaPlaylistPropertyPersistentID
      ))
      items = (plQuery.collections?.first as? MPMediaPlaylist)?.items ?? []
    } else {
      items = query.items ?? []
    }

    return items.map { item in
      let assetURL = item.assetURL
      let protected = item.hasProtectedAsset
      let cloud = item.isCloudItem
      let available = (assetURL != nil) && !protected

      var reason: String?
      if protected {
        reason = "DRM-protected"
      } else if cloud || assetURL == nil {
        reason = "Cloud-only / not downloaded"
      }

      var map: [String: Any] = [
        "persistentId": String(item.persistentID),
        "title": item.title ?? "Unknown",
        "artist": item.artist ?? "",
        "album": item.albumTitle ?? "",
        "durationSec": item.playbackDuration,
        "isAvailable": available,
      ]
      if let url = assetURL?.absoluteString, available {
        map["assetUrl"] = url
      }
      if let reason = reason {
        map["unavailableReason"] = reason
      }
      return map
    }
  }

  private static func fetchAlbums() -> [[String: Any]] {
    let collections = MPMediaQuery.albums().collections ?? []
    return collections.compactMap { col in
      guard let rep = col.representativeItem else { return nil }
      return [
        "id": String(rep.albumPersistentID),
        "title": rep.albumTitle ?? "Unknown Album",
        "subtitle": rep.albumArtist ?? rep.artist ?? "",
        "count": col.count,
        "artworkSongId": String(rep.persistentID),
      ]
    }
  }

  private static func fetchArtists() -> [[String: Any]] {
    let collections = MPMediaQuery.artists().collections ?? []
    return collections.compactMap { col in
      guard let rep = col.representativeItem else { return nil }
      return [
        "id": String(rep.artistPersistentID),
        "title": rep.artist ?? "Unknown Artist",
        "count": col.count,
        "artworkSongId": String(rep.persistentID),
      ]
    }
  }

  private static func fetchPlaylists() -> [[String: Any]] {
    let collections = MPMediaQuery.playlists().collections ?? []
    return collections.compactMap { col in
      guard let pl = col as? MPMediaPlaylist else { return nil }
      return [
        "id": String(pl.persistentID),
        "title": pl.name ?? "Playlist",
        "count": pl.count,
        "artworkSongId": pl.representativeItem.map { String($0.persistentID) } ?? "",
      ]
    }
  }

  private static func fetchArtwork(persistentId: UInt64) -> Data? {
    let query = MPMediaQuery.songs()
    query.addFilterPredicate(MPMediaPropertyPredicate(
      value: NSNumber(value: persistentId),
      forProperty: MPMediaItemPropertyPersistentID
    ))
    guard let item = query.items?.first,
          let artwork = item.artwork,
          let image = artwork.image(at: CGSize(width: 512, height: 512)) else {
      return nil
    }
    return image.jpegData(compressionQuality: 0.85)
  }
}
