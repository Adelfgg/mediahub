/// Supported audio export formats.
enum AudioFormat {
  m4a(
    label: 'M4A (AAC)',
    extension: 'm4a',
    supportsBitrate: true,
    supportsSampleRate: true,
    prefersNativeExporter: true,
    supportsArtwork: true,
  ),
  mp3(
    label: 'MP3',
    extension: 'mp3',
    supportsBitrate: true,
    supportsSampleRate: true,
    prefersNativeExporter: false,
    supportsArtwork: true,
  ),
  wav(
    label: 'WAV',
    extension: 'wav',
    supportsBitrate: false,
    supportsSampleRate: true,
    prefersNativeExporter: false,
    supportsArtwork: false,
  ),
  aac(
    label: 'AAC',
    extension: 'aac',
    supportsBitrate: true,
    supportsSampleRate: true,
    prefersNativeExporter: false,
    supportsArtwork: false,
  ),
  flac(
    label: 'FLAC',
    extension: 'flac',
    supportsBitrate: false,
    supportsSampleRate: true,
    prefersNativeExporter: false,
    supportsArtwork: true,
  ),
  opus(
    label: 'OPUS',
    extension: 'opus',
    supportsBitrate: true,
    supportsSampleRate: true,
    prefersNativeExporter: false,
    supportsArtwork: false,
  );

  const AudioFormat({
    required this.label,
    required this.extension,
    required this.supportsBitrate,
    required this.supportsSampleRate,
    required this.prefersNativeExporter,
    required this.supportsArtwork,
  });

  final String label;
  final String extension;
  final bool supportsBitrate;
  final bool supportsSampleRate;

  /// M4A defaults to Apple's hardware-accelerated `AVAssetExportSession`.
  final bool prefersNativeExporter;
  final bool supportsArtwork;

  static AudioFormat fromName(String? value) {
    for (final f in values) {
      if (f.name == value) return f;
    }
    return AudioFormat.m4a;
  }
}

const kBitratePresets = <int>[96, 128, 192, 256, 320];
const kSampleRatePresets = <int>[44100, 48000];

/// Configuration for converting one or more video files to audio.
class ConversionOptions {
  const ConversionOptions({
    required this.format,
    this.bitrateKbps = 192,
    this.sampleRate = 44100,
    this.copyStreamIfAac = true,
    this.trimStart,
    this.trimEnd,
    this.customOutputName,
    this.preserveMetadata = true,
  });

  final AudioFormat format;
  final int bitrateKbps;
  final int sampleRate;
  final bool copyStreamIfAac;
  final Duration? trimStart;
  final Duration? trimEnd;
  final String? customOutputName;
  final bool preserveMetadata;

  bool get hasTrim =>
      (trimStart != null && trimStart! > Duration.zero) || trimEnd != null;

  String get summaryLabel {
    if (copyStreamIfAac && (format == AudioFormat.m4a || format == AudioFormat.aac)) {
      return '${format.label} • Copy';
    }
    final sr = '${(sampleRate / 1000).toStringAsFixed(sampleRate % 1000 == 0 ? 0 : 1)} kHz';
    if (!format.supportsBitrate) {
      return '${format.label} • $sr';
    }
    return '${format.label} • $bitrateKbps kbps • $sr';
  }

  ConversionOptions copyWith({
    AudioFormat? format,
    int? bitrateKbps,
    int? sampleRate,
    bool? copyStreamIfAac,
    Duration? trimStart,
    Duration? trimEnd,
    String? customOutputName,
    bool? preserveMetadata,
    bool clearTrimStart = false,
    bool clearTrimEnd = false,
    bool clearCustomName = false,
  }) {
    return ConversionOptions(
      format: format ?? this.format,
      bitrateKbps: bitrateKbps ?? this.bitrateKbps,
      sampleRate: sampleRate ?? this.sampleRate,
      copyStreamIfAac: copyStreamIfAac ?? this.copyStreamIfAac,
      trimStart: clearTrimStart ? null : (trimStart ?? this.trimStart),
      trimEnd: clearTrimEnd ? null : (trimEnd ?? this.trimEnd),
      customOutputName: clearCustomName ? null : (customOutputName ?? this.customOutputName),
      preserveMetadata: preserveMetadata ?? this.preserveMetadata,
    );
  }
}
