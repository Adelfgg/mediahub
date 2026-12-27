enum AudioTrackSource { converted, imported, musicLibrary }

/// Unified audio track model for both local app files and iPhone Music library items.
class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.uri,
    required this.title,
    this.artist,
    this.album,
    this.duration = Duration.zero,
    this.sizeBytes = 0,
    this.format = '',
    required this.source,
    this.isAvailable = true,
    this.unavailableReason,
    this.artworkPath,
    this.localPath,
    this.musicPersistentId,
    this.addedAt,
    this.dbId,
  });

  /// Stable key: `file:<relativePath>` or `music:<persistentId>`.
  final String id;

  /// Playable URI (`file://...` or `ipod-library://...`).
  final String uri;
  final String title;
  final String? artist;
  final String? album;
  final Duration duration;
  final int sizeBytes;
  final String format;
  final AudioTrackSource source;

  /// `false` for Apple Music cloud-only or DRM-protected tracks.
  final bool isAvailable;
  final String? unavailableReason;

  /// Optional cached artwork file path on disk (for lock-screen `artUri`).
  final String? artworkPath;

  /// Absolute local file path (for converted/imported files).
  final String? localPath;
  final String? musicPersistentId;
  final DateTime? addedAt;
  final int? dbId;

  bool get isLocalFile => localPath != null && source != AudioTrackSource.musicLibrary;

  AudioTrack copyWith({String? artworkPath, bool? isAvailable, String? unavailableReason}) {
    return AudioTrack(
      id: id,
      uri: uri,
      title: title,
      artist: artist,
      album: album,
      duration: duration,
      sizeBytes: sizeBytes,
      format: format,
      source: source,
      isAvailable: isAvailable ?? this.isAvailable,
      unavailableReason: unavailableReason ?? this.unavailableReason,
      artworkPath: artworkPath ?? this.artworkPath,
      localPath: localPath,
      musicPersistentId: musicPersistentId,
      addedAt: addedAt,
      dbId: dbId,
    );
  }
}

class MusicGroup {
  const MusicGroup({
    required this.id,
    required this.title,
    this.subtitle,
    required this.trackCount,
    this.representativePersistentId,
  });

  final String id;
  final String title;
  final String? subtitle;
  final int trackCount;
  final String? representativePersistentId;
}
