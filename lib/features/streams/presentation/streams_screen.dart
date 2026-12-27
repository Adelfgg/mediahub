import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../player/domain/playback_request.dart';
import '../data/xtream_api_service.dart';
import '../domain/stream_models.dart';
import 'streams_providers.dart';

Future<void> _showIosError(
  BuildContext context, {
  required String title,
  required Object error,
}) async {
  if (!context.mounted) return;
  final message = error.toString().replaceFirst(RegExp(r'^(Exception|FormatException):\s*'), '');
  await showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title),
      content: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(message),
      ),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(AppLocalizations.of(ctx).close),
        ),
      ],
    ),
  );
}

class StreamsScreen extends ConsumerStatefulWidget {
  const StreamsScreen({super.key});

  @override
  ConsumerState<StreamsScreen> createState() => _StreamsScreenState();
}

class _StreamsScreenState extends ConsumerState<StreamsScreen> {
  int _tab = 0; // 0 = Direct URL, 1 = M3U, 2 = Xtream

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = CupertinoTheme.of(context);

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      child: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.navStreams),
            backgroundColor: theme.barBackgroundColor,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<int>(
                  groupValue: _tab,
                  children: {
                    0: Text(l10n.directUrlTab, style: const TextStyle(fontSize: 13)),
                    1: Text(l10n.m3uTab, style: const TextStyle(fontSize: 13)),
                    2: Text(l10n.xtreamTab, style: const TextStyle(fontSize: 13)),
                  },
                  onValueChanged: (s) {
                    if (s != null) {
                      HapticFeedback.selectionClick();
                      setState(() => _tab = s);
                    }
                  },
                ),
              ),
            ),
          ),
        ],
        body: IndexedStack(
          index: _tab,
          children: const [
            _DirectUrlTab(),
            _M3uPlaylistsTab(),
            _XtreamTab(),
          ],
        ),
      ),
    );
  }
}

class _DirectUrlTab extends ConsumerStatefulWidget {
  const _DirectUrlTab();

  @override
  ConsumerState<_DirectUrlTab> createState() => _DirectUrlTabState();
}

class _DirectUrlTabState extends ConsumerState<_DirectUrlTab> {
  final _urlCtrl = TextEditingController();
  final _uaCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  int _streamType = 0; // 0 = Auto, 1 = Live, 2 = VOD

  @override
  void dispose() {
    _urlCtrl.dispose();
    _uaCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _pasteClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) {
      HapticFeedback.selectionClick();
      setState(() => _urlCtrl.text = text);
    }
  }

  Future<void> _play(
    String url, {
    String? userAgent,
    String? referer,
    String? title,
  }) async {
    var cleanUrl = url.trim();
    if (cleanUrl.isEmpty) {
      await _showIosError(
        context,
        title: AppLocalizations.of(context).directUrlTab,
        error: 'Please enter a stream URL (.m3u8, .ts, .mp4, .mkv).',
      );
      return;
    }
    if (!cleanUrl.contains('://')) {
      cleanUrl = 'http://$cleanUrl';
    }

    await ref.read(appDatabaseProvider).upsertUrlHistory(
          url: cleanUrl,
          title: title,
          userAgent: userAgent?.trim().isEmpty ?? true ? null : userAgent!.trim(),
          referer: referer?.trim().isEmpty ?? true ? null : referer!.trim(),
        );

    final headers = <String, String>{
      'User-Agent': (userAgent != null && userAgent.trim().isNotEmpty)
          ? userAgent.trim()
          : XtreamCredentials.defaultUserAgent,
    };
    if (referer != null && referer.trim().isNotEmpty) {
      headers['Referer'] = referer.trim();
    }

    final lower = cleanUrl.toLowerCase();
    final isLive = switch (_streamType) {
      1 => true,
      2 => false,
      _ => lower.endsWith('.ts') || lower.contains('/live/'),
    };

    if (!mounted) return;
    await context.push(
      '/player',
      extra: PlaybackRequest.networkStream(
        url: cleanUrl,
        title: title ?? cleanUrl,
        httpHeaders: headers,
        isLive: isLive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(streamUrlHistoryProvider).valueOrNull ?? const [];

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        CupertinoListSection.insetGrouped(
          header: Text(l10n.directUrlTab.toUpperCase()),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: CupertinoTextField(
                controller: _urlCtrl,
                keyboardType: TextInputType.url,
                autocorrect: false,
                placeholder: l10n.streamUrlHint,
                decoration: null,
                padding: const EdgeInsets.symmetric(vertical: 8),
                suffix: CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: Size.zero,
                  onPressed: _pasteClipboard,
                  child: Icon(
                    CupertinoIcons.doc_on_clipboard,
                    size: 19,
                    color: CupertinoTheme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: CupertinoTextField(
                controller: _uaCtrl,
                autocorrect: false,
                placeholder: l10n.userAgentHint,
                decoration: null,
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: CupertinoTextField(
                controller: _refCtrl,
                autocorrect: false,
                placeholder: l10n.refererHint,
                decoration: null,
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<int>(
                  groupValue: _streamType,
                  children: const {
                    0: Text('Auto', style: TextStyle(fontSize: 12)),
                    1: Text('Live TV', style: TextStyle(fontSize: 12)),
                    2: Text('Video / VOD', style: TextStyle(fontSize: 12)),
                  },
                  onValueChanged: (v) {
                    if (v != null) setState(() => _streamType = v);
                  },
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: CupertinoButton.filled(
            borderRadius: BorderRadius.circular(14),
            onPressed: () => _play(
              _urlCtrl.text,
              userAgent: _uaCtrl.text,
              referer: _refCtrl.text,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(CupertinoIcons.play_fill, size: 18),
                const SizedBox(width: 8),
                Text(
                  l10n.playStream,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (history.isNotEmpty)
          CupertinoListSection.insetGrouped(
            header: Text(l10n.recentUrls.toUpperCase()),
            children: history
                .map(
                  (item) => CupertinoListTile.notched(
                    leading: Icon(
                      CupertinoIcons.play_circle_fill,
                      color: CupertinoTheme.of(context).primaryColor,
                      size: 24,
                    ),
                    title: Text(
                      item.title ?? item.url,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      item.url,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      onPressed: () =>
                          ref.read(appDatabaseProvider).deleteUrlHistory(item.id),
                      child: Icon(
                        CupertinoIcons.xmark_circle_fill,
                        size: 18,
                        color: AppTheme.secondaryLabel(context),
                      ),
                    ),
                    onTap: () => _play(
                      item.url,
                      title: item.title,
                      userAgent: item.userAgent,
                      referer: item.referer,
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _M3uPlaylistsTab extends ConsumerStatefulWidget {
  const _M3uPlaylistsTab();

  @override
  ConsumerState<_M3uPlaylistsTab> createState() => _M3uPlaylistsTabState();
}

class _M3uPlaylistsTabState extends ConsumerState<_M3uPlaylistsTab> {
  static const int _pageSize = 200;

  int? _activePlaylistId;
  String? _selectedGroup;
  String _search = '';
  bool _favoritesOnly = false;
  bool _recentOnly = false;
  bool _importing = false;
  bool _loadingMore = false;
  bool _hasMore = true;

  List<String> _groups = const [];
  List<StreamChannel> _channels = const [];
  Timer? _searchDebounce;
  final ScrollController _listController = ScrollController();

  @override
  void initState() {
    super.initState();
    _listController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _listController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _loadingMore || _activePlaylistId == null) return;
    if (_listController.position.pixels >=
        _listController.position.maxScrollExtent - 400) {
      _loadMoreChannels();
    }
  }

  Future<void> _selectPlaylist(int playlistId) async {
    setState(() {
      _activePlaylistId = playlistId;
      _selectedGroup = null;
      _hasMore = true;
    });
    final db = ref.read(appDatabaseProvider);
    final groups = await db.getGroupsForPlaylist(playlistId);
    final channels = await db.queryChannels(
      playlistId: playlistId,
      limit: _pageSize,
      offset: 0,
    );
    if (mounted) {
      setState(() {
        _groups = groups;
        _channels = channels;
        _hasMore = channels.length == _pageSize;
      });
    }
  }

  Future<void> _reloadChannels() async {
    final pid = _activePlaylistId;
    if (pid == null) return;
    final channels = await ref.read(appDatabaseProvider).queryChannels(
          playlistId: pid,
          group: _selectedGroup,
          search: _search,
          favoritesOnly: _favoritesOnly,
          recentlyWatchedOnly: _recentOnly,
          limit: _pageSize,
          offset: 0,
        );
    if (mounted) {
      setState(() {
        _channels = channels;
        _hasMore = channels.length == _pageSize;
      });
    }
  }

  Future<void> _loadMoreChannels() async {
    final pid = _activePlaylistId;
    if (pid == null || _loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final nextBatch = await ref.read(appDatabaseProvider).queryChannels(
            playlistId: pid,
            group: _selectedGroup,
            search: _search,
            favoritesOnly: _favoritesOnly,
            recentlyWatchedOnly: _recentOnly,
            limit: _pageSize,
            offset: _channels.length,
          );
      if (mounted) {
        setState(() {
          _channels = [..._channels, ...nextBatch];
          _hasMore = nextBatch.length == _pageSize;
        });
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _showAddM3uUrlDialog() async {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.addM3uUrl),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoTextField(
                controller: nameCtrl,
                placeholder: 'Playlist Name',
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: urlCtrl,
                keyboardType: TextInputType.url,
                autocorrect: false,
                placeholder: 'http://server.com/playlist.m3u8',
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    final name = nameCtrl.text;
    final url = urlCtrl.text.trim();
    nameCtrl.dispose();
    urlCtrl.dispose();

    if (ok == true && url.isNotEmpty) {
      setState(() => _importing = true);
      try {
        final id = await ref.read(streamsRepositoryProvider).importM3uFromUrl(
              name: name,
              url: url,
            );
        await _selectPlaylist(id);
      } catch (e) {
        if (mounted) {
          await _showIosError(
            context,
            title: l10n.addM3uUrl,
            error: e,
          );
        }
      } finally {
        if (mounted) setState(() => _importing = false);
      }
    }
  }

  Future<void> _refreshPlaylist(M3uPlaylist playlist) async {
    setState(() => _importing = true);
    try {
      await ref.read(streamsRepositoryProvider).refreshM3uPlaylist(playlist);
      await _selectPlaylist(playlist.id);
    } catch (e) {
      if (mounted) {
        await _showIosError(context, title: playlist.name, error: e);
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _confirmDeletePlaylist(M3uPlaylist playlist) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.delete),
        content: Text(playlist.name),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(appDatabaseProvider).deletePlaylist(playlist.id);
      if (_activePlaylistId == playlist.id && mounted) {
        setState(() {
          _activePlaylistId = null;
          _groups = const [];
          _channels = const [];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final playlists = ref.watch(m3uPlaylistsProvider).valueOrNull ?? const [];

    // Auto-select the first playlist when saved playlists exist
    if (_activePlaylistId == null && playlists.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _activePlaylistId == null && playlists.isNotEmpty) {
          _selectPlaylist(playlists.first.id);
        }
      });
    }

    final activePlaylist = playlists
        .cast<M3uPlaylist?>()
        .firstWhere((p) => p?.id == _activePlaylistId, orElse: () => null);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: CupertinoButton.filled(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  borderRadius: BorderRadius.circular(12),
                  onPressed: _importing ? null : _showAddM3uUrlDialog,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(CupertinoIcons.link, size: 16),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.addM3uUrl,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CupertinoButton(
                  color: AppTheme.groupedSurface(context),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  borderRadius: BorderRadius.circular(12),
                  onPressed: _importing
                      ? null
                      : () async {
                          setState(() => _importing = true);
                          try {
                            final id = await ref
                                .read(streamsRepositoryProvider)
                                .importM3uFromFile();
                            if (id != null) await _selectPlaylist(id);
                          } catch (e) {
                            if (context.mounted) {
                              await _showIosError(
                                context,
                                title: l10n.importM3uFile,
                                error: e,
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _importing = false);
                          }
                        },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.doc_text,
                        size: 16,
                        color: CupertinoTheme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.importM3uFile,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: CupertinoTheme.of(context).primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (activePlaylist != null) ...[
                const SizedBox(width: 8),
                CupertinoButton(
                  color: AppTheme.groupedSurface(context),
                  padding: const EdgeInsets.all(10),
                  borderRadius: BorderRadius.circular(12),
                  onPressed:
                      _importing ? null : () => _refreshPlaylist(activePlaylist),
                  child: Icon(
                    CupertinoIcons.refresh,
                    size: 18,
                    color: CupertinoTheme.of(context).primaryColor,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_importing)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: CupertinoActivityIndicator(),
          ),
        if (playlists.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: playlists.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final pl = playlists[i];
                final selected = _activePlaylistId == pl.id;
                return _IosPill(
                  label: '${pl.name} (${pl.channelCount})',
                  selected: selected,
                  onTap: () => _selectPlaylist(pl.id),
                  onDelete: () => _confirmDeletePlaylist(pl),
                );
              },
            ),
          ),
        if (_activePlaylistId != null) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: CupertinoSearchTextField(
              placeholder: l10n.searchHint,
              onChanged: (v) {
                _search = v;
                _searchDebounce?.cancel();
                _searchDebounce = Timer(
                  const Duration(milliseconds: 220),
                  _reloadChannels,
                );
              },
            ),
          ),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _IosPill(
                  label: l10n.favorites,
                  selected: _favoritesOnly,
                  onTap: () {
                    setState(() {
                      _favoritesOnly = !_favoritesOnly;
                      if (_favoritesOnly) _recentOnly = false;
                    });
                    _reloadChannels();
                  },
                ),
                const SizedBox(width: 8),
                _IosPill(
                  label: l10n.recentlyWatched,
                  selected: _recentOnly,
                  onTap: () {
                    setState(() {
                      _recentOnly = !_recentOnly;
                      if (_recentOnly) _favoritesOnly = false;
                    });
                    _reloadChannels();
                  },
                ),
                const SizedBox(width: 8),
                _IosPill(
                  label: l10n.allGroups,
                  selected: _selectedGroup == null,
                  onTap: () {
                    setState(() => _selectedGroup = null);
                    _reloadChannels();
                  },
                ),
                ..._groups.map(
                  (g) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _IosPill(
                      label: g,
                      selected: _selectedGroup == g,
                      onTap: () {
                        setState(() => _selectedGroup = g);
                        _reloadChannels();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _channels.isEmpty
                ? EmptyStateView(
                    icon: CupertinoIcons.tv,
                    title: l10n.m3uTab,
                    body: 'No channels match the current filter.',
                  )
                : ListView.builder(
                    controller: _listController,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: _channels.length + (_loadingMore ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (i >= _channels.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CupertinoActivityIndicator()),
                        );
                      }
                      final ch = _channels[i];
                      final isFirst = i == 0;
                      final isLast = i == _channels.length - 1;
                      return Container(
                        decoration: BoxDecoration(
                          color: AppTheme.groupedSurface(context),
                          borderRadius: BorderRadius.vertical(
                            top: isFirst
                                ? const Radius.circular(14)
                                : Radius.zero,
                            bottom: isLast
                                ? const Radius.circular(14)
                                : Radius.zero,
                          ),
                          border: isLast
                              ? null
                              : Border(
                                  bottom: BorderSide(
                                    color: AppTheme.separator(context),
                                    width: 0.5,
                                  ),
                                ),
                        ),
                        child: CupertinoListTile(
                          leadingSize: 44,
                          leading: _ChannelLogo(url: ch.logoUrl),
                          title: Text(
                            ch.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            ch.groupTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () async {
                              HapticFeedback.selectionClick();
                              await ref
                                  .read(appDatabaseProvider)
                                  .toggleChannelFavorite(ch.id, !ch.isFavorite);
                              await _reloadChannels();
                            },
                            child: Icon(
                              ch.isFavorite
                                  ? CupertinoIcons.star_fill
                                  : CupertinoIcons.star,
                              color: ch.isFavorite
                                  ? CupertinoColors.systemYellow
                                  : AppTheme.secondaryLabel(context),
                              size: 20,
                            ),
                          ),
                          onTap: () async {
                            await ref
                                .read(appDatabaseProvider)
                                .markChannelWatched(ch.id);
                            if (!context.mounted) return;
                            final headers = <String, String>{
                              'User-Agent': ch.userAgent ??
                                  XtreamCredentials.defaultUserAgent,
                            };
                            if (ch.referer != null && ch.referer!.isNotEmpty) {
                              headers['Referer'] = ch.referer!;
                            }
                            await context.push(
                              '/player',
                              extra: PlaybackRequest.networkStream(
                                url: ch.streamUrl,
                                title: ch.name,
                                httpHeaders: headers,
                                isLive: true,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ] else
          Expanded(
            child: EmptyStateView(
              icon: CupertinoIcons.tv,
              title: l10n.m3uTab,
              body:
                  'Add an M3U / M3U8 URL or import a playlist from Files to browse live channels.',
              actionLabel: l10n.addM3uUrl,
              onAction: _showAddM3uUrlDialog,
            ),
          ),
      ],
    );
  }
}

class _XtreamTab extends ConsumerStatefulWidget {
  const _XtreamTab();

  @override
  ConsumerState<_XtreamTab> createState() => _XtreamTabState();
}

class _XtreamTabState extends ConsumerState<_XtreamTab> {
  XtreamAccountRecord? _selectedAccount;
  XtreamCredentials? _creds;
  int _section = 0; // 0 = Live, 1 = Movies, 2 = Series
  String _liveFormat = 'm3u8'; // 'm3u8' or 'ts'
  List<XtreamCategory> _categories = const [];
  String? _selectedCategoryId;
  List<XtreamMediaEntry> _entries = const [];
  String _searchQuery = '';
  bool _loading = false;
  bool _addingAccount = false;
  String? _sectionError;

  Future<void> _openAccount(XtreamAccountRecord account) async {
    setState(() {
      _loading = true;
      _sectionError = null;
    });
    try {
      final creds = await ref
          .read(streamsRepositoryProvider)
          .resolveXtreamCredentials(account);
      if (creds == null) {
        if (mounted) {
          await _showIosError(
            context,
            title: account.label,
            error:
                'Saved Keychain credentials were not found. Please remove and re-add this account.',
          );
        }
        return;
      }
      _selectedAccount = account;
      _creds = creds;
      _searchQuery = '';
      await _loadSection(0, fetchCategories: true);
    } catch (e) {
      if (mounted) {
        await _showIosError(context, title: account.label, error: e);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadSection(
    int section, {
    String? categoryId,
    bool fetchCategories = true,
  }) async {
    final creds = _creds;
    if (creds == null) return;
    setState(() {
      _section = section;
      _selectedCategoryId = categoryId;
      _loading = true;
      _sectionError = null;
      if (fetchCategories) _searchQuery = '';
    });
    final api = ref.read(xtreamApiServiceProvider);
    try {
      List<XtreamCategory> cats = _categories;
      if (fetchCategories) {
        final catAction = switch (section) {
          0 => 'get_live_categories',
          1 => 'get_vod_categories',
          _ => 'get_series_categories',
        };
        cats = await api.fetchCategories(creds, catAction);
      }
      final items = switch (section) {
        0 => await api.fetchLiveStreams(creds, categoryId: categoryId),
        1 => await api.fetchVodMovies(creds, categoryId: categoryId),
        _ => await api.fetchSeries(creds, categoryId: categoryId),
      };
      if (mounted) {
        setState(() {
          _categories = cats;
          _entries = items;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _sectionError = e
              .toString()
              .replaceFirst(RegExp(r'^(Exception|FormatException):\s*'), '');
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showAddAccountDialog() async {
    final l10n = AppLocalizations.of(context);
    final labelCtrl = TextEditingController();
    final serverCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.addXtreamAccount),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoTextField(
                controller: labelCtrl,
                placeholder: 'Account Label',
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: serverCtrl,
                keyboardType: TextInputType.url,
                autocorrect: false,
                placeholder: 'http://server.com:8080',
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: userCtrl,
                autocorrect: false,
                placeholder: l10n.username,
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: passCtrl,
                obscureText: true,
                autocorrect: false,
                placeholder: l10n.password,
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    final label = labelCtrl.text;
    final server = serverCtrl.text;
    final user = userCtrl.text;
    final pass = passCtrl.text;
    labelCtrl.dispose();
    serverCtrl.dispose();
    userCtrl.dispose();
    passCtrl.dispose();

    if (ok == true) {
      if (server.trim().isEmpty || user.trim().isEmpty || pass.trim().isEmpty) {
        if (mounted) {
          await _showIosError(
            context,
            title: l10n.addXtreamAccount,
            error: 'Server URL, username, and password are all required.',
          );
        }
        return;
      }
      setState(() => _addingAccount = true);
      try {
        await ref.read(streamsRepositoryProvider).addXtreamAccount(
              label: label,
              serverUrl: server,
              username: user,
              password: pass,
            );
      } catch (e) {
        if (mounted) {
          await _showIosError(
            context,
            title: l10n.addXtreamAccount,
            error: e,
          );
        }
      } finally {
        if (mounted) setState(() => _addingAccount = false);
      }
    }
  }

  Future<void> _openSeriesSheet(XtreamMediaEntry series) async {
    final creds = _creds;
    if (creds == null) return;
    setState(() => _loading = true);
    Map<int, List<XtreamEpisode>> seasons;
    try {
      seasons = await ref
          .read(xtreamApiServiceProvider)
          .fetchSeriesEpisodes(creds, series.id);
    } catch (e) {
      if (mounted) {
        await _showIosError(context, title: series.name, error: e);
      }
      return;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    if (!mounted) return;
    final sortedKeys = seasons.keys.toList()..sort();

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.82,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: CupertinoPageScaffold(
            backgroundColor:
                CupertinoColors.systemGroupedBackground.resolveFrom(ctx),
            navigationBar: CupertinoNavigationBar(
              middle: Text(
                series.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppLocalizations.of(ctx).close),
              ),
            ),
            child: sortedKeys.isEmpty
                ? EmptyStateView(
                    icon: CupertinoIcons.film,
                    title: series.name,
                    body: 'No episodes returned by this IPTV server.',
                  )
                : ListView(
                    children: [
                      if (series.plot != null && series.plot!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                          child: Text(
                            series.plot!,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: AppTheme.secondaryLabel(ctx),
                            ),
                          ),
                        ),
                      for (final seasonNum in sortedKeys)
                        CupertinoListSection.insetGrouped(
                          header: Text('SEASON $seasonNum'),
                          children: seasons[seasonNum]!
                              .map(
                                (ep) => CupertinoListTile.notched(
                                  title: Text(
                                    'E${ep.episodeNumber} · ${ep.title}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: const CupertinoListTileChevron(),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    context.push(
                                      '/player',
                                      extra: PlaybackRequest.networkStream(
                                        url: creds.seriesEpisodeUrl(
                                          ep.id,
                                          ep.containerExtension,
                                        ),
                                        title: '${series.name} — ${ep.title}',
                                        httpHeaders: creds.defaultHeaders,
                                        isLive: false,
                                      ),
                                    );
                                  },
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  List<XtreamMediaEntry> get _filteredEntries {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _entries;
    return _entries.where((e) => e.name.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(xtreamAccountsProvider).valueOrNull ?? const [];

    if (_selectedAccount == null) {
      return ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: CupertinoButton.filled(
              borderRadius: BorderRadius.circular(14),
              onPressed: _addingAccount ? null : _showAddAccountDialog,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_addingAccount)
                    const CupertinoActivityIndicator(
                      color: CupertinoColors.white,
                    )
                  else
                    const Icon(CupertinoIcons.add, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.addXtreamAccount,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (accounts.isEmpty)
            SizedBox(
              height: 300,
              child: EmptyStateView(
                icon: CupertinoIcons.antenna_radiowaves_left_right,
                title: l10n.xtreamTab,
                body:
                    'Sign in with your Xtream Codes server URL, username, and password to browse Live TV, Movies, and Series.',
              ),
            )
          else
            CupertinoListSection.insetGrouped(
              header: const Text('SAVED ACCOUNTS'),
              children: accounts
                  .map(
                    (acc) {
                      final isActive =
                          (acc.status ?? 'Active').toLowerCase() == 'active';
                      return CupertinoListTile.notched(
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: (isActive
                                    ? CupertinoColors.systemGreen
                                    : CupertinoColors.systemRed)
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            CupertinoIcons.tv_fill,
                            size: 18,
                            color: isActive
                                ? CupertinoColors.systemGreen
                                : CupertinoColors.systemRed,
                          ),
                        ),
                        title: Text(acc.label),
                        subtitle: Text(
                          '${acc.status ?? "Active"} · ${l10n.expiresOn}: ${acc.expiresAt != null ? Formatters.shortDate(acc.expiresAt!) : "Unlimited"}',
                        ),
                        trailing: CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => ref
                              .read(streamsRepositoryProvider)
                              .removeXtreamAccount(acc),
                          child: const Icon(
                            CupertinoIcons.trash,
                            color: CupertinoColors.systemRed,
                            size: 19,
                          ),
                        ),
                        onTap: () => _openAccount(acc),
                      );
                    },
                  )
                  .toList(),
            ),
        ],
      );
    }

    final filtered = _filteredEntries;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.groupedSurface(context),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                onPressed: () => setState(() {
                  _selectedAccount = null;
                  _creds = null;
                  _entries = const [];
                  _categories = const [];
                }),
                child: const Icon(CupertinoIcons.chevron_back, size: 22),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedAccount!.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${_selectedAccount!.status ?? "Active"} · ${_selectedAccount!.expiresAt != null ? Formatters.shortDate(_selectedAccount!.expiresAt!) : "No expiry"}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.secondaryLabel(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (_section == 0)
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  minimumSize: Size.zero,
                  color: AppTheme.tertiaryFill(context),
                  borderRadius: BorderRadius.circular(10),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _liveFormat = _liveFormat == 'm3u8' ? 'ts' : 'm3u8';
                    });
                  },
                  child: Text(
                    '.$_liveFormat',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: CupertinoTheme.of(context).primaryColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: CupertinoSlidingSegmentedControl<int>(
              groupValue: _section,
              children: {
                0: Text(l10n.liveTv, style: const TextStyle(fontSize: 13)),
                1: Text(l10n.moviesVod, style: const TextStyle(fontSize: 13)),
                2: Text(l10n.series, style: const TextStyle(fontSize: 13)),
              },
              onValueChanged: (s) {
                if (s != null) {
                  HapticFeedback.selectionClick();
                  _loadSection(s, fetchCategories: true);
                }
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: CupertinoSearchTextField(
            placeholder: l10n.searchHint,
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        if (_categories.isNotEmpty)
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              itemCount: _categories.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  return _IosPill(
                    label: l10n.allGroups,
                    selected: _selectedCategoryId == null,
                    onTap: () =>
                        _loadSection(_section, fetchCategories: false),
                  );
                }
                final cat = _categories[i - 1];
                return _IosPill(
                  label: cat.name,
                  selected: _selectedCategoryId == cat.id,
                  onTap: () => _loadSection(
                    _section,
                    categoryId: cat.id,
                    fetchCategories: false,
                  ),
                );
              },
            ),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: CupertinoActivityIndicator(),
          ),
        if (_sectionError != null)
          Expanded(
            child: EmptyStateView(
              icon: CupertinoIcons.exclamationmark_triangle,
              title: 'Could Not Load Content',
              body: _sectionError!,
              actionLabel: l10n.retry,
              onAction: () => _loadSection(
                _section,
                categoryId: _selectedCategoryId,
                fetchCategories: true,
              ),
            ),
          )
        else
          Expanded(
            child: filtered.isEmpty && !_loading
                ? EmptyStateView(
                    icon: CupertinoIcons.tv,
                    title: 'Nothing Found',
                    body: 'Try another category or clear your search filter.',
                  )
                : _section == 0
                    ? _buildLiveList(filtered)
                    : _buildPosterGrid(filtered),
          ),
      ],
    );
  }

  Widget _buildLiveList(List<XtreamMediaEntry> items) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final entry = items[i];
        final isFirst = i == 0;
        final isLast = i == items.length - 1;
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.groupedSurface(context),
            borderRadius: BorderRadius.vertical(
              top: isFirst ? const Radius.circular(14) : Radius.zero,
              bottom: isLast ? const Radius.circular(14) : Radius.zero,
            ),
            border: isLast
                ? null
                : Border(
                    bottom: BorderSide(
                      color: AppTheme.separator(context),
                      width: 0.5,
                    ),
                  ),
          ),
          child: CupertinoListTile(
            leadingSize: 44,
            leading: _ChannelLogo(url: entry.posterUrl),
            title: Text(
              entry.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const CupertinoListTileChevron(),
            onTap: () {
              final creds = _creds;
              if (creds == null) return;
              context.push(
                '/player',
                extra: PlaybackRequest.networkStream(
                  url: creds.liveStreamUrl(entry.id, ext: _liveFormat),
                  fallbackUrl: creds.liveStreamFallbackUrl(
                    entry.id,
                    primaryExt: _liveFormat,
                  ),
                  title: entry.name,
                  httpHeaders: creds.defaultHeaders,
                  isLive: true,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPosterGrid(List<XtreamMediaEntry> items) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 14,
        childAspectRatio: 0.62,
      ),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final entry = items[i];
        return GestureDetector(
          onTap: () {
            final creds = _creds;
            if (creds == null) return;
            if (_section == 2) {
              _openSeriesSheet(entry);
              return;
            }
            context.push(
              '/player',
              extra: PlaybackRequest.networkStream(
                url: creds.movieStreamUrl(entry.id, entry.containerExtension),
                title: entry.name,
                httpHeaders: creds.defaultHeaders,
                isLive: false,
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        color: AppTheme.groupedSurface(context),
                        child: entry.posterUrl != null &&
                                entry.posterUrl!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: entry.posterUrl!,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => Icon(
                                  CupertinoIcons.film,
                                  color: AppTheme.secondaryLabel(context),
                                ),
                              )
                            : Icon(
                                CupertinoIcons.film,
                                color: AppTheme.secondaryLabel(context),
                              ),
                      ),
                      if (entry.rating != null &&
                          entry.rating!.isNotEmpty &&
                          entry.rating != '0')
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: CupertinoColors.black.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '★ ${entry.rating}',
                              style: const TextStyle(
                                color: CupertinoColors.systemYellow,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                entry.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                  color: AppTheme.label(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChannelLogo extends StatelessWidget {
  const _ChannelLogo({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 44,
        height: 44,
        color: AppTheme.tertiaryFill(context),
        child: url != null && url!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.contain,
                errorWidget: (_, __, ___) => Icon(
                  CupertinoIcons.tv,
                  size: 20,
                  color: AppTheme.secondaryLabel(context),
                ),
              )
            : Icon(
                CupertinoIcons.tv,
                size: 20,
                color: AppTheme.secondaryLabel(context),
              ),
      ),
    );
  }
}

class _IosPill extends StatelessWidget {
  const _IosPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.onDelete,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? primary : AppTheme.tertiaryFill(context),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? CupertinoColors.white : AppTheme.label(context),
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDelete,
                child: Icon(
                  CupertinoIcons.xmark_circle_fill,
                  size: 16,
                  color: selected
                      ? CupertinoColors.white.withValues(alpha: 0.85)
                      : AppTheme.secondaryLabel(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
