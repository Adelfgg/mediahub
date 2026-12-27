import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/app_database.dart';
import '../data/m3u_repository.dart';
import '../data/xtream_repository.dart';
import '../domain/stream_models.dart';

part 'streams_controller.g.dart';

@riverpod
Stream<List<M3uPlaylistRow>> m3uPlaylists(Ref ref) =>
    ref.watch(m3uRepositoryProvider).watchPlaylists();

@riverpod
Stream<List<FavoriteChannelRow>> favoriteChannels(Ref ref) =>
    ref.watch(m3uRepositoryProvider).watchFavorites();

@riverpod
Stream<List<RecentChannelRow>> recentChannels(Ref ref) =>
    ref.watch(m3uRepositoryProvider).watchRecents();

@riverpod
Stream<List<UrlHistoryRow>> urlHistory(Ref ref) =>
    ref.watch(m3uRepositoryProvider).watchUrlHistory();

@Riverpod(keepAlive: true)
class XtreamAccounts extends _$XtreamAccounts {
  @override
  Future<List<XtreamAccount>> build() => ref.watch(xtreamRepositoryProvider).loadAccounts();

  Future<XtreamAccount> addAccount({
    required String serverUrl,
    required String username,
    required String password,
    String? label,
  }) async {
    final account = await ref.read(xtreamRepositoryProvider).addAndAuthenticate(
          serverUrl: serverUrl,
          username: username,
          password: password,
          label: label,
        );
    ref.invalidateSelf();
    await future;
    return account;
  }

  Future<void> deleteAccount(String id) async {
    await ref.read(xtreamRepositoryProvider).deleteAccount(id);
    ref.invalidateSelf();
    await future;
  }
}
