import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../domain/audio_track.dart';

class MusicLibraryChannel {
  static const _channel = MethodChannel('com.mediahub/music_library');

  Future<bool> requestAuthorization() async {
    final granted =
        await _channel.invokeMethod<bool>('requestAuthorization') ?? false;
    return granted;
  }

  Future<List<AudioTrack>> fetchSongs() async {
    final rawList =
        await _channel.invokeMethod<List<dynamic>>('getSongs') ?? const [];
    return rawList.whereType<Map<dynamic, dynamic>>().map((map) {
      final assetUrl = map['assetUrl'] as String?;
      final isAvailable = (map['isAvailable'] as bool?) ?? (assetUrl != null);
      final durationSec = (map['durationSec'] as num?)?.toDouble() ?? 0.0;
      final artwork = map['artwork'] as Uint8List?;
      return AudioTrack(
        id: map['id']?.toString() ?? '',
        title: (map['title'] as String?) ?? 'Unknown Track',
        artist: (map['artist'] as String?) ?? 'Unknown Artist',
        album: (map['album'] as String?) ?? 'Unknown Album',
        duration: Duration(milliseconds: (durationSec * 1000).round()),
        origin: AudioOrigin.musicLibrary,
        isAvailable: isAvailable && assetUrl != null && assetUrl.isNotEmpty,
        uri: assetUrl,
        artworkBytes: artwork,
      );
    }).toList();
  }

  Future<List<MusicPlaylistSummary>> fetchPlaylists() async {
    final rawList =
        await _channel.invokeMethod<List<dynamic>>('getPlaylists') ?? const [];
    return rawList.whereType<Map<dynamic, dynamic>>().map((map) {
      final ids = ((map['songIds'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList();
      return MusicPlaylistSummary(
        id: map['id']?.toString() ?? '',
        name: (map['name'] as String?) ?? 'Playlist',
        songCount: (map['songCount'] as int?) ?? ids.length,
        songIds: ids,
      );
    }).toList();
  }
}
