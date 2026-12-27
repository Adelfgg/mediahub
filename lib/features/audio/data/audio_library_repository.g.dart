// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_library_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(audioLibraryRepository)
final audioLibraryRepositoryProvider = AudioLibraryRepositoryProvider._();

final class AudioLibraryRepositoryProvider
    extends
        $FunctionalProvider<
          AudioLibraryRepository,
          AudioLibraryRepository,
          AudioLibraryRepository
        >
    with $Provider<AudioLibraryRepository> {
  AudioLibraryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioLibraryRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioLibraryRepositoryHash();

  @$internal
  @override
  $ProviderElement<AudioLibraryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AudioLibraryRepository create(Ref ref) {
    return audioLibraryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioLibraryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioLibraryRepository>(value),
    );
  }
}

String _$audioLibraryRepositoryHash() =>
    r'11ccf1ca8fc4e6db51d42f52130c5d653e9cd33d';
