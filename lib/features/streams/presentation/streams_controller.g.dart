// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'streams_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(m3uPlaylists)
final m3uPlaylistsProvider = M3uPlaylistsProvider._();

final class M3uPlaylistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<M3uPlaylistRow>>,
          List<M3uPlaylistRow>,
          Stream<List<M3uPlaylistRow>>
        >
    with
        $FutureModifier<List<M3uPlaylistRow>>,
        $StreamProvider<List<M3uPlaylistRow>> {
  M3uPlaylistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'm3uPlaylistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$m3uPlaylistsHash();

  @$internal
  @override
  $StreamProviderElement<List<M3uPlaylistRow>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<M3uPlaylistRow>> create(Ref ref) {
    return m3uPlaylists(ref);
  }
}

String _$m3uPlaylistsHash() => r'c67ab36bb121b0a76417dcf122d83c6786ba4549';

@ProviderFor(favoriteChannels)
final favoriteChannelsProvider = FavoriteChannelsProvider._();

final class FavoriteChannelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FavoriteChannelRow>>,
          List<FavoriteChannelRow>,
          Stream<List<FavoriteChannelRow>>
        >
    with
        $FutureModifier<List<FavoriteChannelRow>>,
        $StreamProvider<List<FavoriteChannelRow>> {
  FavoriteChannelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteChannelsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteChannelsHash();

  @$internal
  @override
  $StreamProviderElement<List<FavoriteChannelRow>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FavoriteChannelRow>> create(Ref ref) {
    return favoriteChannels(ref);
  }
}

String _$favoriteChannelsHash() => r'cb2f3814e4e712a1dcb8a2a78afc5d1b174dd62e';

@ProviderFor(recentChannels)
final recentChannelsProvider = RecentChannelsProvider._();

final class RecentChannelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecentChannelRow>>,
          List<RecentChannelRow>,
          Stream<List<RecentChannelRow>>
        >
    with
        $FutureModifier<List<RecentChannelRow>>,
        $StreamProvider<List<RecentChannelRow>> {
  RecentChannelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentChannelsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentChannelsHash();

  @$internal
  @override
  $StreamProviderElement<List<RecentChannelRow>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecentChannelRow>> create(Ref ref) {
    return recentChannels(ref);
  }
}

String _$recentChannelsHash() => r'30e12fb21b7466ede268b0762d6b61b9444c183b';

@ProviderFor(urlHistory)
final urlHistoryProvider = UrlHistoryProvider._();

final class UrlHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<UrlHistoryRow>>,
          List<UrlHistoryRow>,
          Stream<List<UrlHistoryRow>>
        >
    with
        $FutureModifier<List<UrlHistoryRow>>,
        $StreamProvider<List<UrlHistoryRow>> {
  UrlHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'urlHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$urlHistoryHash();

  @$internal
  @override
  $StreamProviderElement<List<UrlHistoryRow>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<UrlHistoryRow>> create(Ref ref) {
    return urlHistory(ref);
  }
}

String _$urlHistoryHash() => r'73c17b6febe2fd16dfc328bf441207550db8c74b';

@ProviderFor(XtreamAccounts)
final xtreamAccountsProvider = XtreamAccountsProvider._();

final class XtreamAccountsProvider
    extends $AsyncNotifierProvider<XtreamAccounts, List<XtreamAccount>> {
  XtreamAccountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'xtreamAccountsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$xtreamAccountsHash();

  @$internal
  @override
  XtreamAccounts create() => XtreamAccounts();
}

String _$xtreamAccountsHash() => r'9bcb4e6c8c416e37c2785773343e38ecfa9dfdcf';

abstract class _$XtreamAccounts extends $AsyncNotifier<List<XtreamAccount>> {
  FutureOr<List<XtreamAccount>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<XtreamAccount>>, List<XtreamAccount>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<XtreamAccount>>, List<XtreamAccount>>,
              AsyncValue<List<XtreamAccount>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
