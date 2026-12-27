// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'xtream_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(xtreamRepository)
final xtreamRepositoryProvider = XtreamRepositoryProvider._();

final class XtreamRepositoryProvider
    extends
        $FunctionalProvider<
          XtreamRepository,
          XtreamRepository,
          XtreamRepository
        >
    with $Provider<XtreamRepository> {
  XtreamRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'xtreamRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$xtreamRepositoryHash();

  @$internal
  @override
  $ProviderElement<XtreamRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  XtreamRepository create(Ref ref) {
    return xtreamRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(XtreamRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<XtreamRepository>(value),
    );
  }
}

String _$xtreamRepositoryHash() => r'4515c9120eb7497d426eaf699a396f079f9249b5';
