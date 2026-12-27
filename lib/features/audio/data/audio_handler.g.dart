// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_handler.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Overridden in `main()` with the initialized [MediaHubAudioHandler].

@ProviderFor(audioHandler)
final audioHandlerProvider = AudioHandlerProvider._();

/// Overridden in `main()` with the initialized [MediaHubAudioHandler].

final class AudioHandlerProvider
    extends
        $FunctionalProvider<
          MediaHubAudioHandler,
          MediaHubAudioHandler,
          MediaHubAudioHandler
        >
    with $Provider<MediaHubAudioHandler> {
  /// Overridden in `main()` with the initialized [MediaHubAudioHandler].
  AudioHandlerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioHandlerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioHandlerHash();

  @$internal
  @override
  $ProviderElement<MediaHubAudioHandler> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MediaHubAudioHandler create(Ref ref) {
    return audioHandler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MediaHubAudioHandler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MediaHubAudioHandler>(value),
    );
  }
}

String _$audioHandlerHash() => r'a01d689b11b17c9f5852e6621f4acede36be2e4f';
