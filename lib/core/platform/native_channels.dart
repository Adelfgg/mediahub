/// Names of all MethodChannels / EventChannels shared with ios/Runner Swift code.
abstract final class NativeChannels {
  /// AVAssetExportSession based M4A exporter (methods).
  static const audioExporter = 'mediahub/audio_exporter';

  /// Progress events for the exporter: {"jobId": String, "progress": double}.
  static const audioExporterProgress = 'mediahub/audio_exporter/progress';

  /// MPMediaQuery music library access.
  static const musicLibrary = 'mediahub/music_library';

  /// AVPlayerViewController fallback player with native Picture-in-Picture.
  static const nativePlayer = 'mediahub/native_player';

  /// Files opened with "Open in MediaHub" / share sheet.
  static const incomingFiles = 'mediahub/incoming_files';
}
