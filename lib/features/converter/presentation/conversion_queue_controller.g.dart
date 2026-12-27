// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversion_queue_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ConversionQueueController)
final conversionQueueControllerProvider = ConversionQueueControllerProvider._();

final class ConversionQueueControllerProvider
    extends $NotifierProvider<ConversionQueueController, ConversionQueueState> {
  ConversionQueueControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversionQueueControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversionQueueControllerHash();

  @$internal
  @override
  ConversionQueueController create() => ConversionQueueController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConversionQueueState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConversionQueueState>(value),
    );
  }
}

String _$conversionQueueControllerHash() =>
    r'58d81b95bab532a571d063949e7965c2fa04d716';

abstract class _$ConversionQueueController
    extends $Notifier<ConversionQueueState> {
  ConversionQueueState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ConversionQueueState, ConversionQueueState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ConversionQueueState, ConversionQueueState>,
              ConversionQueueState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(conversionHistory)
final conversionHistoryProvider = ConversionHistoryProvider._();

final class ConversionHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ConversionRecordRow>>,
          List<ConversionRecordRow>,
          Stream<List<ConversionRecordRow>>
        >
    with
        $FutureModifier<List<ConversionRecordRow>>,
        $StreamProvider<List<ConversionRecordRow>> {
  ConversionHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversionHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversionHistoryHash();

  @$internal
  @override
  $StreamProviderElement<List<ConversionRecordRow>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ConversionRecordRow>> create(Ref ref) {
    return conversionHistory(ref);
  }
}

String _$conversionHistoryHash() => r'43a75b59f313fb4cd0e9a675a75a09ceb170624e';
