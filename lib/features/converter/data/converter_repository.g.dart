// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'converter_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(converterRepository)
final converterRepositoryProvider = ConverterRepositoryProvider._();

final class ConverterRepositoryProvider
    extends
        $FunctionalProvider<
          ConverterRepository,
          ConverterRepository,
          ConverterRepository
        >
    with $Provider<ConverterRepository> {
  ConverterRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'converterRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$converterRepositoryHash();

  @$internal
  @override
  $ProviderElement<ConverterRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConverterRepository create(Ref ref) {
    return converterRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConverterRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConverterRepository>(value),
    );
  }
}

String _$converterRepositoryHash() =>
    r'8883c76eb3360ab998d61981509ec7366175d44a';
