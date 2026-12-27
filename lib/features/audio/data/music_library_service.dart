import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/platform/native_channels.dart';
import '../../../core/utils/file_utils.dart';
import '../domain/audio_track.dart';

part 'music_library_service.g.dart';

@Riverpod(keepAlive: true)
MusicLibraryService musicLibraryService(Ref ref) => MusicLibraryService();

/// Dart client for the Swift `MPMediaQuery` platform channel (`MusicLibraryChannel.swift`).
class MusicLibraryService {
  static const _channel = MethodChannel(NativeChannels.musicLibrary);

  Future<List<AudioTrack>> getSongs({
    String? albumId,
    String? artistId,
    String? playlistId,
  }) async {
    try {
      final raw = await _channel.invokeListMethod<Map<dynamic, dynamic>>('getSongs', {
        'albumId': ?albumId,
        'artistId': ?artistId,
        'playlistId': ?playlistId,
      });
      if (raw == null) return const [];
      return raw.map(_mapSong).toList();
    } on MissingPluginException {
      return const [];
    } on PlatformException catch (e, st) {
      AppLogger.w('getSongs failed', e, st);
      rethrow;
    }
  }

  Future<List<MusicGroup>> getAlbums() => _getGroups('getAlbums');
  Future<List<MusicGroup>> getArtists() => _getGroups('getArtists');
  Future<List<MusicGroup>> getPlaylists() => _getGroups('getPlaylists');

  Future<List<MusicGroup>> _getGroups(String method) async {
    try {
      final raw = await _channel.invokeListMethod<Map<dynamic, dynamic>>(method);
      if (raw == null) return const [];
      return raw
          .map(
            (m) => MusicGroup(
              id: (m['id'] ?? '').toString(),
              title: (m['title'] ?? 'Unknown').toString(),
              subtitle: m['subtitle'] as String?,
              trackCount: (m['count'] as num?)?.toInt() ?? 0,
              representativePersistentId: m['artworkSongId']?.toString(),
            ),
          )
          .toList();
    } on MissingPluginException {
      return const [];
    } on PlatformException catch (e, st) {
      AppLogger.w('$method failed', e, st);
      rethrow;
    }
  }

  /// Extracts album artwork bytes into `Application Support/Artwork/<id>.jpg`
  /// so both Flutter UI and `audio_service` lock-screen `artUri` can reuse it.
  Future<String?> getArtworkFile(String persistentId) async {
    if (persistentId.isEmpty) return null;
    final target = File(p.join(FileUtils.artworkDir.path, 'music_$persistentId.jpg'));
    if (target.existsSync() && target.lengthSync() > 0) return target.path;
    try {
      final bytes = await _channel.invokeMethod<Uint8List>('getArtwork', {
        'persistentId': persistentId,
      });
      if (bytes == null || bytes.isEmpty) return null;
      await target.writeAsBytes(bytes, flush: false);
      return target.path;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  AudioTrack _mapSong(Map<dynamic, dynamic> m) {
    final persistentId = (m['persistentId'] ?? '').toString();
    final assetUrl = m['assetUrl'] as String?;
    final isAvailable = (m['isAvailable'] as bool?) ?? (assetUrl != null && assetUrl.isNotEmpty);
    final durationMs = ((m['durationSec'] as num?)?.toDouble() ?? 0) * 1000;
    return AudioTrack(
      id: 'music:$persistentId',
      uri: assetUrl ?? '',
      title: (m['title'] as String?)?.trim().isNotEmpty == true
          ? (m['title'] as String).trim()
          : 'Unknown',
      artist: m['artist'] as String?,
      album: m['album'] as String?,
      duration: Duration(milliseconds: durationMs.round()),
      format: 'APPLE',
      source: AudioTrackSource.musicLibrary,
      isAvailable: isAvailable,
      unavailableReason: m['unavailableReason'] as String?,
      musicPersistentId: persistentId,
    );
  }
}
