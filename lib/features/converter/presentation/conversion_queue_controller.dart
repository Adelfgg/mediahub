import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/utils/haptics.dart';
import '../data/converter_repository.dart';
import '../domain/audio_format.dart';
import '../domain/conversion_job.dart';
import '../domain/conversion_source.dart';

part 'conversion_queue_controller.g.dart';

@immutable
class ConversionQueueState {
  const ConversionQueueState({this.jobs = const []});

  final List<ConversionJob> jobs;

  int get activeCount => jobs.where((j) => j.isActive).length;
}

@Riverpod(keepAlive: true)
class ConversionQueueController extends _$ConversionQueueController {
  static const _uuid = Uuid();
  bool _processing = false;
  final Set<String> _cancelledIds = {};

  @override
  ConversionQueueState build() => const ConversionQueueState();

  void enqueue(List<ConversionSource> sources, ConversionOptions options) {
    final newJobs = sources
        .map(
          (src) => ConversionJob(
            id: _uuid.v4(),
            source: src,
            options: sources.length == 1
                ? options
                : options.copyWith(clearCustomName: true, clearTrimStart: true, clearTrimEnd: true),
          ),
        )
        .toList();
    state = ConversionQueueState(jobs: [...state.jobs, ...newJobs]);
    unawaited(_drainQueue());
  }

  Future<void> _drainQueue() async {
    if (_processing) return;
    _processing = true;
    try {
      while (ref.mounted) {
        final next = state.jobs.where((j) => j.status == ConversionStatus.queued).firstOrNull;
        if (next == null) break;
        await _runJob(next);
      }
    } finally {
      _processing = false;
    }
  }

  Future<void> _runJob(ConversionJob job) async {
    if (_cancelledIds.remove(job.id)) {
      _updateJob(job.id, (j) => j.copyWith(status: ConversionStatus.cancelled, finishedAt: DateTime.now()));
      return;
    }

    try {
      String? inputPath = job.source.localPath;
      if ((inputPath == null || !File(inputPath).existsSync()) && job.source.assetEntity != null) {
        _updateJob(
          job.id,
          (j) => j.copyWith(
            status: ConversionStatus.downloading,
            progress: 0,
            startedAt: DateTime.now(),
          ),
        );
        final handler = PMProgressHandler();
        final sub = handler.stream.listen((s) {
          _updateJob(job.id, (j) => j.copyWith(progress: s.progress.clamp(0.0, 1.0)));
        });
        try {
          final file = await job.source.assetEntity!.loadFile(
            isOrigin: true,
            withSubtype: true,
            progressHandler: handler,
          );
          inputPath = file?.path;
        } finally {
          await sub.cancel();
        }
      }

      if (_cancelledIds.remove(job.id)) {
        _updateJob(job.id, (j) => j.copyWith(status: ConversionStatus.cancelled, finishedAt: DateTime.now()));
        return;
      }

      if (inputPath == null || !File(inputPath).existsSync()) {
        throw const StorageException('Could not access the source video file.');
      }

      _updateJob(
        job.id,
        (j) => j.copyWith(
          status: ConversionStatus.converting,
          progress: 0,
          startedAt: j.startedAt ?? DateTime.now(),
        ),
      );

      final repo = ref.read(converterRepositoryProvider);
      final result = await repo.convert(
        job: job,
        inputPath: inputPath,
        onProgress: (p) => _updateJob(job.id, (j) => j.copyWith(progress: p)),
        onEngineSelected: (engine) => _updateJob(job.id, (j) => j.copyWith(usedEngine: engine)),
      );

      _updateJob(
        job.id,
        (j) => j.copyWith(
          status: ConversionStatus.completed,
          progress: 1.0,
          outputPath: result.outputPath,
          usedEngine: result.engine,
          finishedAt: DateTime.now(),
        ),
      );
      await Haptics.success();
    } on CancelledException {
      _updateJob(job.id, (j) => j.copyWith(status: ConversionStatus.cancelled, finishedAt: DateTime.now()));
    } catch (e, st) {
      AppLogger.e('Conversion job ${job.id} failed', e, st);
      _updateJob(
        job.id,
        (j) => j.copyWith(
          status: ConversionStatus.failed,
          errorMessage: AppException.from(e).message,
          finishedAt: DateTime.now(),
        ),
      );
    }
  }

  Future<void> cancelJob(String jobId) async {
    final job = state.jobs.where((j) => j.id == jobId).firstOrNull;
    if (job == null) return;
    if (job.status == ConversionStatus.queued) {
      _cancelledIds.add(jobId);
      _updateJob(jobId, (j) => j.copyWith(status: ConversionStatus.cancelled, finishedAt: DateTime.now()));
      return;
    }
    if (job.status == ConversionStatus.downloading || job.status == ConversionStatus.converting) {
      _cancelledIds.add(jobId);
      await ref.read(converterRepositoryProvider).cancel(jobId, engine: job.usedEngine);
    }
  }

  void retryJob(String jobId) {
    final job = state.jobs.where((j) => j.id == jobId).firstOrNull;
    if (job == null) return;
    _cancelledIds.remove(jobId);
    _updateJob(
      jobId,
      (j) => j.copyWith(
        status: ConversionStatus.queued,
        progress: 0,
        clearError: true,
      ),
    );
    unawaited(_drainQueue());
  }

  void removeJob(String jobId) {
    state = ConversionQueueState(jobs: state.jobs.where((j) => j.id != jobId).toList());
  }

  void clearFinished() {
    state = ConversionQueueState(jobs: state.jobs.where((j) => j.isActive).toList());
  }

  void _updateJob(String id, ConversionJob Function(ConversionJob) transform) {
    if (!ref.mounted) return;
    state = ConversionQueueState(
      jobs: state.jobs.map((j) => j.id == id ? transform(j) : j).toList(),
    );
  }
}

@riverpod
Stream<List<ConversionRecordRow>> conversionHistory(Ref ref) =>
    ref.watch(converterRepositoryProvider).watchHistory();
