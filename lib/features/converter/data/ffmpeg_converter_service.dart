import 'dart:async';

import 'package:ffmpeg_kit_flutter_new_audio/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_audio/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_audio/return_code.dart';
import 'package:ffmpeg_kit_flutter_new_audio/session.dart';

import '../../../core/services/logger_service.dart';
import '../domain/conversion_job.dart';

class FfmpegConverterService {
  final Map<String, int> _activeSessionIds = {};

  /// Checks whether the first audio stream in the input file is already AAC.
  Future<bool> isSourceAudioAac(String inputPath) async {
    final session = await FFprobeKit.getMediaInformation(inputPath);
    final info = session.getMediaInformation();
    if (info == null) return false;
    final streams = info.getStreams();
    for (final stream in streams) {
      if (stream.getType() == 'audio') {
        final codec = (stream.getCodec() ?? '').toLowerCase();
        return codec == 'aac';
      }
    }
    return false;
  }

  Future<String> convert({
    required String jobId,
    required String inputPath,
    required String outputPath,
    required ConversionOptions options,
    required Duration totalDuration,
    required void Function(double progress) onProgress,
  }) async {
    final completer = Completer<String>();
    final args = _buildCommand(
      inputPath: inputPath,
      outputPath: outputPath,
      options: options,
    );

    final effectiveMs = _effectiveDurationMs(options, totalDuration);

    final session = await FFmpegKit.executeAsync(
      args,
      (Session completedSession) async {
        _activeSessionIds.remove(jobId);
        final rc = await completedSession.getReturnCode();
        if (ReturnCode.isSuccess(rc)) {
          onProgress(1.0);
          completer.complete(outputPath);
        } else if (ReturnCode.isCancel(rc)) {
          completer.completeError(const ConversionCancelledException());
        } else {
          final logs = await completedSession.getOutput();
          AppLogger.error('FFmpeg conversion failed: $logs');
          completer.completeError(
            Exception('FFmpeg failed (code ${rc?.getValue() ?? -1})'),
          );
        }
      },
      null,
      (stats) {
        if (effectiveMs > 0) {
          final timeMs = stats.getTime();
          onProgress((timeMs / effectiveMs).clamp(0.0, 0.99));
        }
      },
    );

    final sessionId = session.getSessionId();
    if (sessionId != null) {
      _activeSessionIds[jobId] = sessionId;
    }

    return completer.future;
  }

  Future<void> cancel(String jobId) async {
    final sessionId = _activeSessionIds.remove(jobId);
    if (sessionId != null) {
      await FFmpegKit.cancel(sessionId);
    }
  }

  int _effectiveDurationMs(ConversionOptions options, Duration total) {
    final start = options.trimStart?.inMilliseconds ?? 0;
    final end = options.trimEnd?.inMilliseconds ?? total.inMilliseconds;
    final diff = end - start;
    return diff > 0 ? diff : total.inMilliseconds;
  }

  String _buildCommand({
    required String inputPath,
    required String outputPath,
    required ConversionOptions options,
  }) {
    final parts = <String>['-y'];

    if (options.trimStart != null && options.trimStart! > Duration.zero) {
      parts.addAll(['-ss', _formatSeconds(options.trimStart!)]);
    }
    parts.addAll(['-i', '"$inputPath"']);
    if (options.trimEnd != null && options.trimEnd! > Duration.zero) {
      final start = options.trimStart ?? Duration.zero;
      final duration = options.trimEnd! - start;
      if (duration > Duration.zero) {
        parts.addAll(['-t', _formatSeconds(duration)]);
      }
    }

    // Drop video track, preserve container metadata
    parts.addAll(['-vn', '-map_metadata', '0']);

    if (options.copyStreamIfCompatible &&
        (options.format == AudioOutputFormat.m4a ||
            options.format == AudioOutputFormat.aac)) {
      parts.addAll(['-c:a', 'copy']);
    } else {
      switch (options.format) {
        case AudioOutputFormat.m4a:
        case AudioOutputFormat.aac:
          parts.addAll([
            '-c:a',
            'aac',
            '-b:a',
            '${options.bitrateKbps}k',
            '-ar',
            '${options.sampleRateHz}',
          ]);
        case AudioOutputFormat.mp3:
          parts.addAll([
            '-c:a',
            'libmp3lame',
            '-b:a',
            '${options.bitrateKbps}k',
            '-ar',
            '${options.sampleRateHz}',
            '-id3v2_version',
            '3',
          ]);
        case AudioOutputFormat.wav:
          parts.addAll([
            '-c:a',
            'pcm_s16le',
            '-ar',
            '${options.sampleRateHz}',
          ]);
        case AudioOutputFormat.flac:
          parts.addAll([
            '-c:a',
            'flac',
            '-ar',
            '${options.sampleRateHz}',
          ]);
        case AudioOutputFormat.opus:
          parts.addAll([
            '-c:a',
            'libopus',
            '-b:a',
            '${options.bitrateKbps}k',
            '-ar',
            '48000',
          ]);
      }
    }

    parts.add('"$outputPath"');
    return parts.join(' ');
  }

  String _formatSeconds(Duration d) {
    return (d.inMilliseconds / 1000.0).toStringAsFixed(3);
  }
}

class ConversionCancelledException implements Exception {
  const ConversionCancelledException();
}
