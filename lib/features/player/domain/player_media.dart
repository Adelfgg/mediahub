import 'package:path/path.dart' as p;

/// Media item played by the shared video player (`media_kit` + native AVPlayer PiP fallback).
class PlayerMedia {
  const PlayerMedia({
    required this.mediaKey,
    required this.uri,
    required this.title,
    this.subtitle,
    this.headers = const {},
    this.isLive = false,
    this.artworkUrl,
    this.isLocalFile = false,
  });

  factory PlayerMedia.localFile(
    String path, {
    String? title,
    String? subtitle,
  }) {
    return PlayerMedia(
      mediaKey: 'file:$path',
      uri: Uri.file(path).toString(),
      title: title ?? p.basename(path),
      subtitle: subtitle,
      isLocalFile: true,
    );
  }

  factory PlayerMedia.network(
    String url, {
    String? title,
    String? subtitle,
    Map<String, String> headers = const {},
    bool isLive = false,
    String? artworkUrl,
  }) {
    return PlayerMedia(
      mediaKey: 'url:$url',
      uri: url,
      title: (title?.trim().isNotEmpty == true) ? title!.trim() : url,
      subtitle: subtitle,
      headers: headers,
      isLive: isLive,
      artworkUrl: artworkUrl,
      isLocalFile: false,
    );
  }

  final String mediaKey;
  final String uri;
  final String title;
  final String? subtitle;
  final Map<String, String> headers;
  final bool isLive;
  final String? artworkUrl;
  final bool isLocalFile;

  /// AVPlayer handles MP4/MOV/M4V/HLS (.m3u8) with native iOS Picture-in-Picture.
  /// Raw MPEG-TS (.ts), MKV, AVI, etc. stay on `media_kit` (libmpv).
  bool get canUseNativePip {
    final parsed = Uri.tryParse(uri);
    final path = (parsed?.path ?? uri).toLowerCase();
    return path.endsWith('.mp4') ||
        path.endsWith('.mov') ||
        path.endsWith('.m4v') ||
        path.endsWith('.m3u8');
  }
}
