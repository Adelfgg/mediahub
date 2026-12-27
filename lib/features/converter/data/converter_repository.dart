import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/file_utils.dart';
import '../domain/audio_format.dart';
import '../domain/conversion_job.dart';
import 'ffmpeg_audio_exporter.dart';
import 'native_audio_exporter.dart';

part 'converter_repository.g.dart';

@Riverpod(keepAlive: true)
ConverterRepository converterRepository(Ref ref) => ConverterRepository(
      db: ref.watch(appDatabaseProvider),
      nativeExporter: ref.watch(nativeAudioExporterProvider),
      ffmpegExporter: ref.watch(ffmpegAudioExporterProvider),
    );

class ConverterRepository {
  ConverterRepository({
    required AppDatabase db,
    required NativeAudioExporter nativeExporter,
    required FfmpegAudioExporter ffmpegExporter,
  })  : _db = db,
        _native = nativeExporter,
        _ffmpeg = ffmpegExporter;

  final AppDatabase _db;
  final NativeAudioExporter _native;
  final FfmpegAudioExporter _ffmpeg;

  Future<AudioProbeResult?> probe(String inputPath) async {
    return (await _native.probe(inputPath)) ?? (await _ffmpeg.probe(inputPath));
  }

  Stream<List<ConversionRecordRow>> watchHistory() {
    return (_db.select(_db.conversionRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(100))
        .watch();
  }

  Future<void> clearHistory() => _db.delete(_db.conversionRecords).go();

  /// Runs a single conversion job and saves the output into `Documents/Converted`.
  Future<({String outputPath, String engine})> convert({
    required ConversionJob job,
    required String inputPath,
    required void Function(double progress) onProgress,
    required void Function(String engine) onEngineSelected,
  }) async {
    final stopwatch = Stopwatch()..start();
    final options = job.options;
    final desiredName = (options.customOutputName?.trim().isNotEmpty ?? false)
        ? options.customOutputName!.trim()
        : p.basenameWithoutExtension(job.source.title);

    final outFile = FileUtils.uniqueFile(
      FileUtils.convertedDir,
      desiredName,
      options.format.extension,
    );

    final probeInfo = await probe(inputPath);
    final isAacSource = probeInfo?.isAac ?? false;
    final copyStream = options.copyStreamIfAac &&
        isAacSource &&
        (options.format == AudioFormat.m4a || options.format == AudioFormat.aac);

    final duration = (probeInfo != null && probeInfo.durationMs > 0)
        ? probeInfo.duration
        : job.source.duration;

    // Route M4A to native AVAssetExportSession when passthrough OR default M4A
    // (when user didn't pick a non-default bitrate/sample rate needing FFmpeg).
    final useNative = options.format == AudioFormat.m4a &&
        (copyStream || (options.bitrateKbps == 192 && options.sampleRate == 44100));

    final engine = useNative ? 'avasset' : 'ffmpeg';
    onEngineSelected(engine);

    try {
      String outputPath;
      if (useNative) {
        final sub = _native.progressFor(job.id).listen(onProgress);
        try {
          outputPath = await _native.exportM4a(
            jobId: job.id,
            inputPath: inputPath,
            outputPath: outFile.path,
            passthrough: copyStream,
            trimStart: options.trimStart,
            trimEnd: options.trimEnd,
            preserveMetadata: options.preserveMetadata,
          );
        } finally {
          await sub.cancel();
        }
      } else {
        outputPath = await _ffmpeg.export(
          jobId: job.id,
          inputPath: inputPath,
          outputPath: outFile.path,
          options: options,
          copyStream: copyStream,
          totalDuration: duration,
          onProgress: onProgress,
        );
      }

      stopwatch.stop();
      final f = File(outputPath);
      final size = f.existsSync() ? await f.length() : 0;
      final relPath = FileUtils.toRelative(outputPath);

      await _db.into(_db.audioLibraryItems).insertOnConflictUpdate(
            AudioLibraryItemsCompanion.insert(
              relativePath: relPath,
              title: p.basenameWithoutExtension(outputPath),
              artist: Value(probeInfo?.artist),
              album: Value(probeInfo?.album),
              durationMs: Value(duration.inMilliseconds),
              sizeBytes: Value(size),
              format: options.format.extension,
              source: 'converted',
              addedAt: DateTime.now(),
            ),
          );

      await _db.into(_db.conversionRecords).insert(
            ConversionRecordsCompanion.insert(
              sourceName: job.source.title,
              outputRelativePath: Value(relPath),
              format: options.format.extension,
              bitrateKbps: Value(copyStream || !options.format.supportsBitrate ? null : options.bitrateKbps),
              sampleRate: Value(copyStream ? probeInfo?.sampleRate : options.sampleRate),
              status: 'completed',
              elapsedMs: Value(stopwatch.elapsedMilliseconds),
              createdAt: DateTime.now(),
            ),
          );

      AppLogger.i('Converted ${job.source.title} -> $relPath via $engine in ${stopwatch.elapsedMilliseconds}ms');
      return (outputPath: outputPath, engine: engine);
    } on CancelledException {
      if (outFile.existsSync()) outFile.deleteSync();
      await _db.into(_db.conversionRecords).insert(
            ConversionRecordsCompanion.insert(
              sourceName: job.source.title,
              format: options.format.extension,
              status: 'cancelled',
              elapsedMs: Value(stopwatch.elapsedMilliseconds),
              createdAt: DateTime.now(),
            ),
          );
      rethrow;
    } catch (e) {
      if (outFile.existsSync()) {
        try {
          outFile.deleteSync();
        } catch (_) {}
      }
      final appErr = AppException.from(e);
      final isCancelled = appErr is CancelledException;
      await _db.into(_db.conversionRecords).insert(
            ConversionRecordsCompanion.insert(
              sourceName: job.source.title,
              format: options.format.extension,
              status: isCancelled ? 'cancelled' : 'failed',
              errorMessage: isCancelled ? const Value.absent() : Value(appErr.message),
              elapsedMs: Value(stopwatch.elapsedMilliseconds),
              createdAt: DateTime.now(),
            ),
          );
      if (isCancelled) throw appErr;
      throw appErr;
    }
  }

  Future<void> cancel(String jobId, {String? engine}) async {
    if (engine == 'avasset') {
      await _native.cancel(jobId);
    } else if (engine == 'ffmpeg') {
      await _ffmpeg.cancel(jobId);
    } else {
      await Future.wait([_native.cancel(jobId), _ffmpeg.cancel(jobId)]);
    }
  }
}
