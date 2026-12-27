// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'music_library_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(musicLibraryService)
final musicLibraryServiceProvider = MusicLibraryServiceProvider._();

final class MusicLibraryServiceProvider
    extends
        $FunctionalProvider<
          MusicLibraryService,
          MusicLibraryService,
          MusicLibraryService
        >
    with $Provider<MusicLibraryService> {
  MusicLibraryServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'musicLibraryServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$musicLibraryServiceHash();

  @$internal
  @override
  $ProviderElement<MusicLibraryService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MusicLibraryService create(Ref ref) {
    return musicLibraryService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MusicLibraryService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MusicLibraryService>(value),
    );
  }
}

String _$musicLibraryServiceHash() =>
    r'f2518833e9ce009eb7f191dc9fff5406371485f2';
