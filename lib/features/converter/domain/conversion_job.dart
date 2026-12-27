enum AudioOutputFormat {
  m4a('m4a', 'M4A (AAC)', usesNativeIosWhenPossible: true),
  mp3('mp3', 'MP3'),
  wav('wav', 'WAV (PCM)'),
  aac('aac', 'AAC'),
  flac('flac', 'FLAC'),
  opus('opus', 'OPUS');

  const AudioOutputFormat(
    this.extension,
    this.label, {
    this.usesNativeIosWhenPossible = false,
  });

  final String extension;
  final String label;
  final bool usesNativeIosWhenPossible;
}

enum ConversionStatus { queued, running, completed, cancelled, failed }

class ConversionOptions {
  const ConversionOptions({
    this.format = AudioOutputFormat.m4a,
    this.bitrateKbps = 192,
    this.sampleRateHz = 44100,
    this.copyStreamIfCompatible = false,
    this.trimStart,
    this.trimEnd,
    required this.outputFileName,
  });

  final AudioOutputFormat format;
  final int bitrateKbps;
  final int sampleRateHz;
  final bool copyStreamIfCompatible;
  final Duration? trimStart;
  final Duration? trimEnd;
  final String outputFileName;

  static const supportedBitrates = [96, 128, 192, 256, 320];
  static const supportedSampleRates = [44100, 48000];
}

class ConversionJob {
  const ConversionJob({
    required this.id,
    required this.sourcePath,
    required this.sourceName,
    required this.options,
    required this.totalDuration,
    this.status = ConversionStatus.queued,
    this.progress = 0.0,
    this.outputPath,
    this.errorMessage,
  });

  final String id;
  final String sourcePath;
  final String sourceName;
  final ConversionOptions options;
  final Duration totalDuration;
  final ConversionStatus status;
  final double progress;
  final String? outputPath;
  final String? errorMessage;

  bool get isActive =>
      status == ConversionStatus.queued || status == ConversionStatus.running;

  ConversionJob copyWith({
    ConversionStatus? status,
    double? progress,
    String? outputPath,
    String? errorMessage,
  }) {
    return ConversionJob(
      id: id,
      sourcePath: sourcePath,
      sourceName: sourceName,
      options: options,
      totalDuration: totalDuration,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      outputPath: outputPath ?? this.outputPath,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
