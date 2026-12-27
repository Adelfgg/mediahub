class PlaybackRequest {
  const PlaybackRequest({
    required this.uri,
    required this.title,
    required this.mediaKey,
    this.fallbackUrl,
    this.isLocalFile = false,
    this.isLive = false,
    this.httpHeaders = const {},
  });

  factory PlaybackRequest.localFile({
    required String filePath,
    required String title,
    String? mediaKey,
  }) {
    return PlaybackRequest(
      uri: filePath,
      title: title,
      mediaKey: mediaKey ?? filePath,
      isLocalFile: true,
      isLive: false,
    );
  }

  factory PlaybackRequest.networkStream({
    required String url,
    required String title,
    String? fallbackUrl,
    Map<String, String> httpHeaders = const {},
    bool isLive = false,
  }) {
    return PlaybackRequest(
      uri: url,
      title: title,
      mediaKey: url,
      fallbackUrl: fallbackUrl,
      isLocalFile: false,
      isLive: isLive,
      httpHeaders: httpHeaders,
    );
  }

  final String uri;
  final String title;
  final String mediaKey;
  final String? fallbackUrl;
  final bool isLocalFile;
  final bool isLive;
  final Map<String, String> httpHeaders;

  /// AVPlayer native iOS PiP supports HLS (.m3u8) and MP4/MOV/M4V containers.
  bool get supportsNativeIosPip {
    final lower = uri.toLowerCase();
    return lower.contains('.m3u8') ||
        lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.m4v');
  }
}
