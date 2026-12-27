import 'audio_format.dart';
import 'conversion_source.dart';

enum ConversionStatus { queued, downloading, converting, completed, failed, cancelled }

class ConversionJob {
  const ConversionJob({
    required this.id,
    required this.source,
    required this.options,
    this.status = ConversionStatus.queued,
    this.progress = 0.0,
    this.outputPath,
    this.errorMessage,
    this.usedEngine,
    this.startedAt,
    this.finishedAt,
  });

  final String id;
  final ConversionSource source;
  final ConversionOptions options;
  final ConversionStatus status;
  final double progress;
  final String? outputPath;
  final String? errorMessage;

  /// `'avasset'` or `'ffmpeg'`.
  final String? usedEngine;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  bool get isActive =>
      status == ConversionStatus.queued ||
      status == ConversionStatus.downloading ||
      status == ConversionStatus.converting;

  ConversionJob copyWith({
    ConversionStatus? status,
    double? progress,
    String? outputPath,
    String? errorMessage,
    String? usedEngine,
    DateTime? startedAt,
    DateTime? finishedAt,
    bool clearError = false,
  }) {
    return ConversionJob(
      id: id,
      source: source,
      options: options,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      outputPath: outputPath ?? this.outputPath,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      usedEngine: usedEngine ?? this.usedEngine,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }
}
