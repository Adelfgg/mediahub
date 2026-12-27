// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'native_audio_exporter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(nativeAudioExporter)
final nativeAudioExporterProvider = NativeAudioExporterProvider._();

final class NativeAudioExporterProvider
    extends
        $FunctionalProvider<
          NativeAudioExporter,
          NativeAudioExporter,
          NativeAudioExporter
        >
    with $Provider<NativeAudioExporter> {
  NativeAudioExporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nativeAudioExporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nativeAudioExporterHash();

  @$internal
  @override
  $ProviderElement<NativeAudioExporter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NativeAudioExporter create(Ref ref) {
    return nativeAudioExporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NativeAudioExporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NativeAudioExporter>(value),
    );
  }
}

String _$nativeAudioExporterHash() =>
    r'68a036b537a26d8318e62be39ccc8e0cbe9737ba';
