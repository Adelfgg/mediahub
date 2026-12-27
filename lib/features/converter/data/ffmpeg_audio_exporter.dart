import 'dart:async';

import 'package:ffmpeg_kit_flutter_new_audio/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_audio/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_audio/return_code.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/audio_format.dart';
import 'native_audio_exporter.dart';

part 'ffmpeg_audio_exporter.g.dart';

@Riverpod(keepAlive: true)
FfmpegAudioExporter ffmpegAudioExporter(Ref ref) => FfmpegAudioExporter();

/// Uses `ffmpeg_kit_flutter_new_audio` (FFmpeg 9.1, audio-only variant) for
/// MP3, WAV, AAC, FLAC, OPUS, and custom-bitrate M4A re-encoding.
class FfmpegAudioExporter {
  final Map<String, int> _activeSessionIds = {};

  Future<AudioProbeResult?> probe(String inputPath) async {
    try {
      final session = await FFprobeKit.getMediaInformation(inputPath);
      final info = session.getMediaInformation();
      if (info == null) return null;

      String? codec;
      int? sampleRate;
      var hasArtwork = false;
      for (final stream in info.getStreams()) {
        final type = stream.getType()?.toLowerCase();
        if (type == 'audio' && codec == null) {
          codec = stream.getCodec();
          sampleRate = int.tryParse(stream.getSampleRate() ?? '');
        }
        if (type == 'video' && (stream.getAllProperties()?['disposition']?['attached_pic'] == 1)) {
          hasArtwork = true;
        }
      }

      final durationSec = double.tryParse(info.getDuration() ?? '') ?? 0;
      final tags = info.getTags();
      return AudioProbeResult(
        audioCodec: codec,
        durationMs: (durationSec * 1000).round(),
        sampleRate: sampleRate,
        hasArtwork: hasArtwork,
        title: tags?['title'] as String?,
        artist: tags?['artist'] as String?,
        album: tags?['album'] as String?,
      );
    } catch (e, st) {
      AppLogger.w('FFprobe failed for $inputPath', e, st);
      return null;
    }
  }

  Future<String> export({
    required String jobId,
    required String inputPath,
    required String outputPath,
    required ConversionOptions options,
    required bool copyStream,
    required Duration totalDuration,
    required void Function(double progress) onProgress,
  }) async {
    final start = options.trimStart;
    final end = options.trimEnd;
    final targetMs = _targetDurationMs(totalDuration, start, end);

    final args = <String>['-y'];

    if (start != null && start > Duration.zero) {
      args.addAll(['-ss', _ffmpegTime(start)]);
    }

    args.addAll(['-i', inputPath]);

    if (end != null && end > (start ?? Duration.zero)) {
      final clip = end - (start ?? Duration.zero);
      args.addAll(['-t', _ffmpegTime(clip)]);
    }

    // Drop video streams unless we want to keep attached cover art on compatible containers.
    args.add('-vn');

    if (options.preserveMetadata) {
      args.addAll(['-map_metadata', '0']);
    } else {
      args.addAll(['-map_metadata', '-1']);
    }

    if (copyStream && (options.format == AudioFormat.m4a || options.format == AudioFormat.aac)) {
      args.addAll(['-c:a', 'copy']);
    } else {
      switch (options.format) {
        case AudioFormat.m4a:
          args.addAll([
            '-c:a',
            'aac',
            '-b:a',
            '${options.bitrateKbps}k',
            '-ar',
            '${options.sampleRate}',
          ]);
        case AudioFormat.aac:
          args.addAll([
            '-c:a',
            'aac',
            '-b:a',
            '${options.bitrateKbps}k',
            '-ar',
            '${options.sampleRate}',
            '-f',
            'adts',
          ]);
        case AudioFormat.mp3:
          args.addAll([
            '-c:a',
            'libmp3lame',
            '-b:a',
            '${options.bitrateKbps}k',
            '-ar',
            '${options.sampleRate}',
          ]);
        case AudioFormat.wav:
          args.addAll([
            '-c:a',
            'pcm_s16le',
            '-ar',
            '${options.sampleRate}',
          ]);
        case AudioFormat.flac:
          args.addAll([
            '-c:a',
            'flac',
            '-ar',
            '${options.sampleRate}',
          ]);
        case AudioFormat.opus:
          args.addAll([
            '-c:a',
            'libopus',
            '-b:a',
            '${options.bitrateKbps}k',
            '-ar',
            '48000',
          ]);
      }
    }

    if (options.format == AudioFormat.m4a) {
      args.addAll(['-movflags', '+faststart']);
    }

    args.add(outputPath);

    AppLogger.i('FFmpeg job $jobId: ffmpeg ${args.join(' ')}');

    final completer = Completer<String>();
    final session = await FFmpegKit.executeWithArgumentsAsync(
      args,
      (completedSession) async {
        _activeSessionIds.remove(jobId);
        final rc = await completedSession.getReturnCode();
        if (ReturnCode.isSuccess(rc)) {
          onProgress(1.0);
          if (!completer.isCompleted) completer.complete(outputPath);
        } else if (ReturnCode.isCancel(rc)) {
          if (!completer.isCompleted) completer.completeError(const CancelledException());
        } else {
          final logs = await completedSession.getLogsAsString();
          final tail = logs.length > 400 ? logs.substring(logs.length - 400) : logs;
          AppLogger.e('FFmpeg failed for $jobId (rc=$rc): $tail');
          if (!completer.isCompleted) {
            completer.completeError(NativeException('FFmpeg exited with code $rc: $tail'));
          }
        }
      },
      null,
      (stats) {
        if (targetMs > 0) {
          final ratio = (stats.getTime() / targetMs).clamp(0.0, 0.99);
          onProgress(ratio);
        }
      },
    );

    final sid = session.getSessionId();
    if (sid != null) _activeSessionIds[jobId] = sid;

    return completer.future;
  }

  Future<void> cancel(String jobId) async {
    final sid = _activeSessionIds.remove(jobId);
    if (sid != null) {
      await FFmpegKit.cancel(sid);
    }
  }

  int _targetDurationMs(Duration total, Duration? start, Duration? end) {
    final s = start ?? Duration.zero;
    final e = end ?? total;
    final diff = e - s;
    return diff.inMilliseconds > 0 ? diff.inMilliseconds : total.inMilliseconds;
  }

  String _ffmpegTime(Duration d) {
    final ms = d.inMilliseconds;
    final seconds = ms / 1000.0;
    return seconds.toStringAsFixed(3);
  }
}
