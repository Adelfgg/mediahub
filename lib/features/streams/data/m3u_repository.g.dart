// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'm3u_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(m3uRepository)
final m3uRepositoryProvider = M3uRepositoryProvider._();

final class M3uRepositoryProvider
    extends $FunctionalProvider<M3uRepository, M3uRepository, M3uRepository>
    with $Provider<M3uRepository> {
  M3uRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'm3uRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$m3uRepositoryHash();

  @$internal
  @override
  $ProviderElement<M3uRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  M3uRepository create(Ref ref) {
    return m3uRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(M3uRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<M3uRepository>(value),
    );
  }
}

String _$m3uRepositoryHash() => r'f9bd3dd6762093bf67dc0271749c5c6ad2f13810';
