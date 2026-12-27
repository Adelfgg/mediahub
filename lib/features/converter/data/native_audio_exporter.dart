import 'dart:async';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/platform/native_channels.dart';

part 'native_audio_exporter.g.dart';

class AudioProbeResult {
  const AudioProbeResult({
    this.audioCodec,
    this.durationMs = 0,
    this.sampleRate,
    this.hasArtwork = false,
    this.title,
    this.artist,
    this.album,
  });

  final String? audioCodec;
  final int durationMs;
  final int? sampleRate;
  final bool hasArtwork;
  final String? title;
  final String? artist;
  final String? album;

  bool get isAac {
    final c = (audioCodec ?? '').toLowerCase();
    return c == 'aac' || c == 'mp4a' || c.contains('aac');
  }

  Duration get duration => Duration(milliseconds: durationMs);
}

@Riverpod(keepAlive: true)
NativeAudioExporter nativeAudioExporter(Ref ref) => NativeAudioExporter();

/// Dart client for the Swift `AVAssetExportSession` exporter (`ios/Runner/Channels/AudioExporterChannel.swift`).
class NativeAudioExporter {
  static const _method = MethodChannel(NativeChannels.audioExporter);
  static const _events = EventChannel(NativeChannels.audioExporterProgress);

  Stream<Map<dynamic, dynamic>>? _broadcast;

  Stream<double> progressFor(String jobId) {
    _broadcast ??= _events
        .receiveBroadcastStream()
        .where((e) => e is Map)
        .cast<Map<dynamic, dynamic>>()
        .asBroadcastStream();
    return _broadcast!
        .where((e) => e['jobId'] == jobId)
        .map((e) => ((e['progress'] as num?) ?? 0).toDouble().clamp(0.0, 1.0));
  }

  Future<AudioProbeResult?> probe(String inputPath) async {
    try {
      final res = await _method.invokeMapMethod<String, dynamic>('probe', {
        'inputPath': inputPath,
      });
      if (res == null) return null;
      return AudioProbeResult(
        audioCodec: res['audioCodec'] as String?,
        durationMs: (res['durationMs'] as num?)?.toInt() ?? 0,
        sampleRate: (res['sampleRate'] as num?)?.toInt(),
        hasArtwork: (res['hasArtwork'] as bool?) ?? false,
        title: res['title'] as String?,
        artist: res['artist'] as String?,
        album: res['album'] as String?,
      );
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e, st) {
      AppLogger.w('Native probe failed for $inputPath', e, st);
      return null;
    }
  }

  Future<String> exportM4a({
    required String jobId,
    required String inputPath,
    required String outputPath,
    required bool passthrough,
    Duration? trimStart,
    Duration? trimEnd,
    required bool preserveMetadata,
  }) async {
    final result = await _method.invokeMethod<String>('exportM4a', {
      'jobId': jobId,
      'inputPath': inputPath,
      'outputPath': outputPath,
      'passthrough': passthrough,
      'trimStartMs': trimStart?.inMilliseconds,
      'trimEndMs': trimEnd?.inMilliseconds,
      'preserveMetadata': preserveMetadata,
    });
    if (result == null || result.isEmpty) {
      throw PlatformException(code: 'export_failed', message: 'No output path returned');
    }
    return result;
  }

  Future<void> cancel(String jobId) async {
    try {
      await _method.invokeMethod<void>('cancel', {'jobId': jobId});
    } on MissingPluginException {
      // Ignore in tests.
    } on PlatformException catch (e) {
      AppLogger.w('Native export cancel failed for $jobId', e);
    }
  }
}
