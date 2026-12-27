import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/db/app_database.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/state_views.dart';
import '../../player/domain/player_media.dart';
import '../data/m3u_repository.dart';
import 'streams_controller.dart';

/// Paginated, indexed M3U channel browser built to stay smooth with 10,000+ channels.
class M3uChannelsScreen extends ConsumerStatefulWidget {
  const M3uChannelsScreen({super.key, required this.playlistId});
  final int playlistId;

  @override
  ConsumerState<M3uChannelsScreen> createState() => _M3uChannelsScreenState();
}

class _M3uChannelsScreenState extends ConsumerState<M3uChannelsScreen> {
  static const _pageSize = 200;

  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  String _playlistName = '';
  List<String> _groups = const [];
  String? _selectedGroup;
  String _query = '';

  final List<M3uChannelRow> _channels = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _init();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final repo = ref.read(m3uRepositoryProvider);
    final pl = await repo.getPlaylist(widget.playlistId);
    final groups = await repo.getGroups(widget.playlistId);
    if (!mounted) return;
    setState(() {
      _playlistName = pl?.name ?? '';
      _groups = groups;
    });
    await _reloadChannels();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 400) {
      _loadMore();
    }
  }

  Future<void> _reloadChannels() async {
    setState(() {
      _loading = true;
      _hasMore = true;
    });
    final page = await ref.read(m3uRepositoryProvider).queryChannels(
          widget.playlistId,
          group: _selectedGroup,
          query: _query,
          limit: _pageSize,
          offset: 0,
        );
    if (!mounted) return;
    setState(() {
      _channels
        ..clear()
        ..addAll(page);
      _loading = false;
      _hasMore = page.length == _pageSize;
    });
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _loading) return;
    setState(() => _loadingMore = true);
    final page = await ref.read(m3uRepositoryProvider).queryChannels(
          widget.playlistId,
          group: _selectedGroup,
          query: _query,
          limit: _pageSize,
          offset: _channels.length,
        );
    if (!mounted) return;
    setState(() {
      _channels.addAll(page);
      _loadingMore = false;
      _hasMore = page.length == _pageSize;
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      _query = value;
      _reloadChannels();
    });
  }

  void _showGroupPicker() {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        builder: (_, ctrl) => Column(
          children: [
            ListTile(title: Text(l10n.chooseGroup, style: const TextStyle(fontWeight: FontWeight.w700))),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: ctrl,
                children: [
                  ListTile(
                    title: Text(l10n.allGroups),
                    trailing: _selectedGroup == null ? const Icon(Icons.check_rounded) : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() => _selectedGroup = null);
                      _reloadChannels();
                    },
                  ),
                  for (final g in _groups)
                    ListTile(
                      title: Text(g),
                      trailing: _selectedGroup == g ? const Icon(Icons.check_rounded) : null,
                      onTap: () {
                        Navigator.pop(ctx);
                        setState(() => _selectedGroup = g);
                        _reloadChannels();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final favUrls = (ref.watch(favoriteChannelsProvider).value ?? const []).map((e) => e.url).toSet();

    return Scaffold(
      appBar: AppBar(
        title: Text(_playlistName.isEmpty ? l10n.m3uPlaylists : _playlistName),
        actions: [
          if (_groups.isNotEmpty)
            IconButton(
              tooltip: l10n.chooseGroup,
              icon: const Icon(Icons.folder_outlined),
              onPressed: _showGroupPicker,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          _query = '';
                          _reloadChannels();
                        },
                      )
                    : null,
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          if (_groups.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _groups.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final group = i == 0 ? null : _groups[i - 1];
                  return ChoiceChip(
                    label: Text(group ?? l10n.allGroups),
                    selected: _selectedGroup == group,
                    onSelected: (_) {
                      Haptics.selection();
                      setState(() => _selectedGroup = group);
                      _reloadChannels();
                    },
                  );
                },
              ),
            ),
          const SizedBox(height: 4),
          Expanded(
            child: _loading
                ? const LoadingView()
                : _channels.isEmpty
                    ? EmptyState(icon: Icons.tv_off_rounded, title: l10n.noChannelsFound)
                    : ListView.builder(
                        controller: _scrollCtrl,
                        itemCount: _channels.length + (_loadingMore ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == _channels.length) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator.adaptive()),
                            );
                          }
                          final ch = _channels[i];
                          final isFav = favUrls.contains(ch.url);
                          final headers = <String, String>{
                            if (ch.userAgent != null && ch.userAgent!.isNotEmpty)
                              'User-Agent': ch.userAgent!,
                            if (ch.referrer != null && ch.referrer!.isNotEmpty)
                              'Referer': ch.referrer!,
                          };

                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 44,
                                height: 44,
                                color: context.colors.surfaceContainerHighest,
                                child: ch.logo != null && ch.logo!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: ch.logo!,
                                        fit: BoxFit.contain,
                                        errorWidget: (_, _, _) =>
                                            const Icon(Icons.tv_rounded, size: 20),
                                      )
                                    : const Icon(Icons.tv_rounded, size: 20),
                              ),
                            ),
                            title: Text(ch.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: ch.groupTitle.isNotEmpty
                                ? Text(ch.groupTitle, maxLines: 1, overflow: TextOverflow.ellipsis)
                                : null,
                            trailing: IconButton(
                              icon: Icon(
                                isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: isFav ? Colors.amber : null,
                              ),
                              onPressed: () {
                                Haptics.selection();
                                ref.read(m3uRepositoryProvider).toggleFavorite(
                                      url: ch.url,
                                      name: ch.name,
                                      logo: ch.logo,
                                      groupTitle: ch.groupTitle,
                                      headers: headers,
                                    );
                              },
                            ),
                            onTap: () {
                              ref.read(m3uRepositoryProvider).recordRecent(
                                    url: ch.url,
                                    name: ch.name,
                                    logo: ch.logo,
                                    headers: headers,
                                  );
                              context.push(
                                Routes.player,
                                extra: PlayerMedia.network(
                                  ch.url,
                                  title: ch.name,
                                  subtitle: ch.groupTitle,
                                  headers: headers,
                                  isLive: true,
                                  artworkUrl: ch.logo,
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
