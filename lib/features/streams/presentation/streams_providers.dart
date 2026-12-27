import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../data/streams_repository.dart';
import '../data/xtream_api_service.dart';

final xtreamApiServiceProvider = Provider<XtreamApiService>((ref) {
  return XtreamApiService();
});

final streamsRepositoryProvider = Provider<StreamsRepository>((ref) {
  return StreamsRepository(
    db: ref.watch(appDatabaseProvider),
    xtreamApi: ref.watch(xtreamApiServiceProvider),
  );
});

final streamUrlHistoryProvider = StreamProvider<List<StreamUrlHistoryData>>((ref) {
  return ref.watch(appDatabaseProvider).watchUrlHistory();
});

final m3uPlaylistsProvider = StreamProvider<List<M3uPlaylist>>((ref) {
  return ref.watch(appDatabaseProvider).watchPlaylists();
});

final xtreamAccountsProvider = StreamProvider<List<XtreamAccountRecord>>((ref) {
  return ref.watch(appDatabaseProvider).watchXtreamAccounts();
});
