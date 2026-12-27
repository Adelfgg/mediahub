// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'videos_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(VideosController)
final videosControllerProvider = VideosControllerProvider._();

final class VideosControllerProvider
    extends $NotifierProvider<VideosController, VideosState> {
  VideosControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'videosControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$videosControllerHash();

  @$internal
  @override
  VideosController create() => VideosController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VideosState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VideosState>(value),
    );
  }
}

String _$videosControllerHash() => r'4de59bed97c33007b5a4a5a139278436fce81f8c';

abstract class _$VideosController extends $Notifier<VideosState> {
  VideosState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VideosState, VideosState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VideosState, VideosState>,
              VideosState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
