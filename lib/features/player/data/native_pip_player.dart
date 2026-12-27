import 'package:flutter/services.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/platform/native_channels.dart';

class NativePipResult {
  const NativePipResult({required this.positionMs, required this.wasPlaying});
  final int positionMs;
  final bool wasPlaying;
}

/// Dart wrapper for `ios/Runner/Channels/NativePlayerChannel.swift`.
/// Presents Apple's `AVPlayerViewController` with native Picture-in-Picture for
/// AVPlayer-compatible streams/files (`.m3u8`, `.mp4`, `.mov`, `.m4v`).
class NativePipPlayer {
  static const _channel = MethodChannel(NativeChannels.nativePlayer);

  static Future<NativePipResult?> present({
    required String uri,
    required Map<String, String> headers,
    required int positionMs,
    required double rate,
    required String title,
    required bool isLive,
  }) async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('presentPipPlayer', {
        'uri': uri,
        'headers': headers,
        'positionMs': positionMs,
        'rate': rate,
        'title': title,
        'isLive': isLive,
      });
      if (res == null) return null;
      return NativePipResult(
        positionMs: (res['positionMs'] as num?)?.toInt() ?? positionMs,
        wasPlaying: (res['wasPlaying'] as bool?) ?? false,
      );
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e, st) {
      AppLogger.w('Native PiP player failed', e, st);
      return null;
    }
  }
}
