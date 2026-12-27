import 'dart:async';

import 'package:flutter/services.dart';

class NativeAudioConverterChannel {
  static const _methodChannel = MethodChannel('com.mediahub/audio_converter');
  static const _progressChannel =
      EventChannel('com.mediahub/audio_converter/progress');

  StreamSubscription<dynamic>? _progressSub;

  /// Exports M4A natively via iOS AVAssetExportSession (supports instant passthrough/copy or AppleM4A).
  Future<String> exportToM4a({
    required String jobId,
    required String inputPath,
    required String outputPath,
    required bool copyStream,
    Duration? trimStart,
    Duration? trimEnd,
    void Function(double progress)? onProgress,
  }) async {
    await _progressSub?.cancel();
    if (onProgress != null) {
      _progressSub = _progressChannel.receiveBroadcastStream().listen((event) {
        if (event is Map && event['jobId'] == jobId) {
          final p = (event['progress'] as num?)?.toDouble() ?? 0.0;
          onProgress(p.clamp(0.0, 1.0));
        }
      });
    }

    try {
      final result = await _methodChannel.invokeMethod<String>('exportM4a', {
        'jobId': jobId,
        'inputPath': inputPath,
        'outputPath': outputPath,
        'copyStream': copyStream,
        'startMs': trimStart?.inMilliseconds,
        'endMs': trimEnd?.inMilliseconds,
      });
      if (result == null) {
        throw PlatformException(
          code: 'EMPTY_RESULT',
          message: 'AVAssetExportSession returned no output path.',
        );
      }
      return result;
    } finally {
      await _progressSub?.cancel();
      _progressSub = null;
    }
  }

  Future<void> cancel(String jobId) async {
    await _methodChannel.invokeMethod<void>('cancelExport', {'jobId': jobId});
  }
}
