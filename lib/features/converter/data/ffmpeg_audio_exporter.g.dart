// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ffmpeg_audio_exporter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ffmpegAudioExporter)
final ffmpegAudioExporterProvider = FfmpegAudioExporterProvider._();

final class FfmpegAudioExporterProvider
    extends
        $FunctionalProvider<
          FfmpegAudioExporter,
          FfmpegAudioExporter,
          FfmpegAudioExporter
        >
    with $Provider<FfmpegAudioExporter> {
  FfmpegAudioExporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ffmpegAudioExporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ffmpegAudioExporterHash();

  @$internal
  @override
  $ProviderElement<FfmpegAudioExporter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FfmpegAudioExporter create(Ref ref) {
    return ffmpegAudioExporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FfmpegAudioExporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FfmpegAudioExporter>(value),
    );
  }
}

String _$ffmpegAudioExporterHash() =>
    r'78964a48c62064ed625725de028223215b9572a5';
