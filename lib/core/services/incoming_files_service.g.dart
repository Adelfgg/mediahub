// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'incoming_files_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(incomingFilesService)
final incomingFilesServiceProvider = IncomingFilesServiceProvider._();

final class IncomingFilesServiceProvider
    extends
        $FunctionalProvider<
          IncomingFilesService,
          IncomingFilesService,
          IncomingFilesService
        >
    with $Provider<IncomingFilesService> {
  IncomingFilesServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomingFilesServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomingFilesServiceHash();

  @$internal
  @override
  $ProviderElement<IncomingFilesService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IncomingFilesService create(Ref ref) {
    return incomingFilesService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IncomingFilesService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IncomingFilesService>(value),
    );
  }
}

String _$incomingFilesServiceHash() =>
    r'c19fb737baf988e7d9aa19bb29b9b162801e1c97';
