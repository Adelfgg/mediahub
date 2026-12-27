import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/services/storage_service.dart';
import '../../audio/presentation/audio_providers.dart';
import '../data/ffmpeg_converter_service.dart';
import '../data/native_converter_channel.dart';
import '../domain/conversion_job.dart';

final nativeConverterProvider = Provider<NativeAudioConverterChannel>((ref) {
  return NativeAudioConverterChannel();
});

final ffmpegConverterProvider = Provider<FfmpegConverterService>((ref) {
  return FfmpegConverterService();
});

class ConverterQueueController extends StateNotifier<List<ConversionJob>> {
  ConverterQueueController(this._ref) : super(const []);

  final Ref _ref;
  final _uuid = const Uuid();
  bool _isProcessing = false;

  Future<void> enqueue({
    required String sourcePath,
    required String sourceName,
    required Duration totalDuration,
    required ConversionOptions options,
  }) async {
    final job = ConversionJob(
      id: _uuid.v4(),
      sourcePath: sourcePath,
      sourceName: sourceName,
      options: options,
      totalDuration: totalDuration,
    );
    state = [...state, job];
    await _processQueue();
  }

  Future<void> cancelJob(String jobId) async {
    final idx = state.indexWhere((j) => j.id == jobId);
    if (idx == -1) return;
    final job = state[idx];

    if (job.status == ConversionStatus.queued) {
      _updateJob(jobId, (j) => j.copyWith(status: ConversionStatus.cancelled));
      return;
    }

    if (job.status == ConversionStatus.running) {
      await _ref.read(nativeConverterProvider).cancel(jobId);
      await _ref.read(ffmpegConverterProvider).cancel(jobId);
      _updateJob(jobId, (j) => j.copyWith(status: ConversionStatus.cancelled));
    }
  }

  void clearFinished() {
    state = state.where((j) => j.isActive).toList();
  }

  Future<void> _processQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      while (true) {
        final nextIndex =
            state.indexWhere((j) => j.status == ConversionStatus.queued);
        if (nextIndex == -1) break;
        await _runJob(state[nextIndex]);
      }
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _runJob(ConversionJob job) async {
    _updateJob(
      job.id,
      (j) => j.copyWith(status: ConversionStatus.running, progress: 0.0),
    );

    try {
      final outDir = await StorageService.convertedAudioDir;
      final outPath = await StorageService.uniqueFilePath(
        outDir,
        job.options.outputFileName,
        job.options.format.extension,
      );

      final useNativeM4a = Platform.isIOS &&
          job.options.format == AudioOutputFormat.m4a &&
          job.options.bitrateKbps == 192 &&
          job.options.sampleRateHz == 44100;

      String finalPath;
      if (useNativeM4a) {
        try {
          finalPath = await _ref.read(nativeConverterProvider).exportToM4a(
                jobId: job.id,
                inputPath: job.sourcePath,
                outputPath: outPath,
                copyStream: job.options.copyStreamIfCompatible,
                trimStart: job.options.trimStart,
                trimEnd: job.options.trimEnd,
                onProgress: (p) => _updateJob(
                  job.id,
                  (j) => j.copyWith(progress: p),
                ),
              );
        } catch (nativeError) {
          AppLogger.warn(
            'Native AVAssetExportSession fallback to FFmpeg: $nativeError',
          );
          finalPath = await _runFfmpeg(job, outPath);
        }
      } else {
        finalPath = await _runFfmpeg(job, outPath);
      }

      final fileSize = await File(finalPath).length();
      await _ref.read(appDatabaseProvider).insertConversionRecord(
            ConversionRecordsCompanion.insert(
              sourceName: job.sourceName,
              outputPath: finalPath,
              format: job.options.format.extension,
              bitrateKbps: job.options.bitrateKbps,
              sampleRateHz: job.options.sampleRateHz,
              fileSizeBytes: Value(fileSize),
            ),
          );

      _updateJob(
        job.id,
        (j) => j.copyWith(
          status: ConversionStatus.completed,
          progress: 1.0,
          outputPath: finalPath,
        ),
      );

      // Refresh My Audio tab automatically
      _ref.invalidate(myAudioFilesProvider);
    } on ConversionCancelledException {
      _updateJob(
        job.id,
        (j) => j.copyWith(status: ConversionStatus.cancelled),
      );
    } catch (e, st) {
      AppLogger.error('Conversion job failed: ${job.sourceName}', e, st);
      _updateJob(
        job.id,
        (j) => j.copyWith(
          status: ConversionStatus.failed,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<String> _runFfmpeg(ConversionJob job, String outPath) {
    return _ref.read(ffmpegConverterProvider).convert(
          jobId: job.id,
          inputPath: job.sourcePath,
          outputPath: outPath,
          options: job.options,
          totalDuration: job.totalDuration,
          onProgress: (p) => _updateJob(
            job.id,
            (j) => j.copyWith(progress: p),
          ),
        );
  }

  void _updateJob(
    String id,
    ConversionJob Function(ConversionJob current) transform,
  ) {
    state = [
      for (final item in state)
        if (item.id == id) transform(item) else item,
    ];
  }
}

final converterQueueProvider =
    StateNotifierProvider<ConverterQueueController, List<ConversionJob>>((ref) {
  return ConverterQueueController(ref);
});
