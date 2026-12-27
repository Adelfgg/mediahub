import 'dart:typed_data';

enum AudioOrigin { converted, imported, musicLibrary }

enum AudioSortField { date, title, size }

class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.origin,
    required this.isAvailable,
    this.uri,
    this.filePath,
    this.sizeBytes = 0,
    this.modifiedAt,
    this.artworkBytes,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final Duration duration;
  final AudioOrigin origin;

  /// False when an Apple Music item has no assetURL (FairPlay DRM or cloud-only).
  final bool isAvailable;
  final String? uri;
  final String? filePath;
  final int sizeBytes;
  final DateTime? modifiedAt;
  final Uint8List? artworkBytes;

  String? get playableUri {
    if (!isAvailable) return null;
    if (filePath != null) return Uri.file(filePath!).toString();
    return uri;
  }
}

class MusicPlaylistSummary {
  const MusicPlaylistSummary({
    required this.id,
    required this.name,
    required this.songCount,
    required this.songIds,
  });

  final String id;
  final String name;
  final int songCount;
  final List<String> songIds;
}
