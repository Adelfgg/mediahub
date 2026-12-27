import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../player/domain/player_media.dart';
import '../../../settings/presentation/settings_controller.dart';
import '../../data/m3u_repository.dart';
import '../../data/xtream_repository.dart';
import '../../domain/stream_models.dart';

class XtreamHomeScreen extends ConsumerStatefulWidget {
  const XtreamHomeScreen({super.key, required this.accountId});
  final String accountId;

  @override
  ConsumerState<XtreamHomeScreen> createState() => _XtreamHomeScreenState();
}

class _XtreamHomeScreenState extends ConsumerState<XtreamHomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  XtreamAccount? _account;
  bool _loading = true;
  Object? _error;

  List<XtreamCategory> _liveCats = const [];
  List<XtreamCategory> _vodCats = const [];
  List<XtreamCategory> _seriesCats = const [];

  List<XtreamLiveStream> _live = const [];
  List<XtreamVodItem> _vod = const [];
  List<XtreamSeriesItem> _series = const [];

  String? _selectedLiveCat;
  String? _selectedVodCat;
  String? _selectedSeriesCat;
  String _query = '';
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(xtreamRepositoryProvider);
      final acc = await repo.getAccount(widget.accountId);
      if (acc == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final results = await Future.wait<dynamic>([
        repo.getLiveCategories(acc),
        repo.getVodCategories(acc),
        repo.getSeriesCategories(acc),
        repo.getLiveStreams(acc),
        repo.getVodStreams(acc),
        repo.getSeries(acc),
      ]);
      if (!mounted) return;
      setState(() {
        _account = acc;
        _liveCats = results[0] as List<XtreamCategory>;
        _vodCats = results[1] as List<XtreamCategory>;
        _seriesCats = results[2] as List<XtreamCategory>;
        _live = results[3] as List<XtreamLiveStream>;
        _vod = results[4] as List<XtreamVodItem>;
        _series = results[5] as List<XtreamSeriesItem>;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final acc = _account;
    final q = _query.trim().toLowerCase();
    final liveExt = ref.watch(settingsControllerProvider.select((s) => s.xtreamLiveExtension));

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.search,
                  border: InputBorder.none,
                  filled: false,
                ),
                onChanged: (v) => setState(() => _query = v),
              )
            : Text(acc?.label ?? 'Xtream Codes'),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) _query = '';
            }),
          ),
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.liveTv),
            Tab(text: l10n.movies),
            Tab(text: l10n.series),
          ],
        ),
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(error: _error!, onRetry: _load)
              : acc == null
                  ? EmptyState(icon: Icons.error_outline_rounded, title: l10n.errorTitle)
                  : Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          color: context.colors.surfaceContainerHigh,
                          child: Text(
                            [
                              if (acc.status != null) l10n.accountStatus(acc.status!),
                              acc.expDate != null
                                  ? l10n.expiresOn(Formatters.date(acc.expDate, context.localeName))
                                  : l10n.noExpiry,
                            ].join(' • '),
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildLiveTab(acc, q, liveExt),
                              _buildVodTab(acc, q),
                              _buildSeriesTab(acc, q),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildCategoryBar(
    List<XtreamCategory> categories,
    String? selected,
    ValueChanged<String?> onSelect,
  ) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = i == 0 ? null : categories[i - 1];
          return ChoiceChip(
            label: Text(cat?.name ?? context.l10n.all),
            selected: selected == cat?.id,
            onSelected: (_) {
              Haptics.selection();
              onSelect(cat?.id);
            },
          );
        },
      ),
    );
  }

  Widget _buildLiveTab(XtreamAccount acc, String q, String liveExt) {
    final items = _live.where((s) {
      if (_selectedLiveCat != null && s.categoryId != _selectedLiveCat) return false;
      return q.isEmpty || s.name.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        _buildCategoryBar(_liveCats, _selectedLiveCat, (id) => setState(() => _selectedLiveCat = id)),
        Expanded(
          child: items.isEmpty
              ? EmptyState(icon: Icons.tv_off_rounded, title: context.l10n.noChannelsFound)
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final ch = items[i];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 44,
                          height: 44,
                          color: context.colors.surfaceContainerHighest,
                          child: ch.icon != null
                              ? CachedNetworkImage(
                                  imageUrl: ch.icon!,
                                  fit: BoxFit.contain,
                                  errorWidget: (_, _, _) => const Icon(Icons.tv_rounded),
                                )
                              : const Icon(Icons.tv_rounded),
                        ),
                      ),
                      title: Text(ch.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: const Icon(Icons.play_arrow_rounded),
                      onTap: () {
                        final url = acc.liveUrl(ch.streamId, ext: liveExt);
                        ref.read(m3uRepositoryProvider).recordRecent(
                              url: url,
                              name: ch.name,
                              logo: ch.icon,
                            );
                        context.push(
                          Routes.player,
                          extra: PlayerMedia.network(
                            url,
                            title: ch.name,
                            isLive: true,
                            artworkUrl: ch.icon,
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildVodTab(XtreamAccount acc, String q) {
    final items = _vod.where((m) {
      if (_selectedVodCat != null && m.categoryId != _selectedVodCat) return false;
      return q.isEmpty || m.name.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        _buildCategoryBar(_vodCats, _selectedVodCat, (id) => setState(() => _selectedVodCat = id)),
        Expanded(
          child: items.isEmpty
              ? EmptyState(icon: Icons.movie_outlined, title: context.l10n.noChannelsFound)
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 150,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final m = items[i];
                    return _PosterCard(
                      title: m.name,
                      imageUrl: m.poster,
                      rating: m.rating,
                      onTap: () => context.push(Routes.xtreamMovie(acc.id, m.streamId)),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSeriesTab(XtreamAccount acc, String q) {
    final items = _series.where((s) {
      if (_selectedSeriesCat != null && s.categoryId != _selectedSeriesCat) return false;
      return q.isEmpty || s.name.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        _buildCategoryBar(_seriesCats, _selectedSeriesCat, (id) => setState(() => _selectedSeriesCat = id)),
        Expanded(
          child: items.isEmpty
              ? EmptyState(icon: Icons.video_collection_outlined, title: context.l10n.noChannelsFound)
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 150,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final s = items[i];
                    return _PosterCard(
                      title: s.name,
                      imageUrl: s.cover,
                      rating: s.rating,
                      onTap: () => context.push(Routes.xtreamSeries(acc.id, s.seriesId)),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({
    required this.title,
    this.imageUrl,
    this.rating,
    required this.onTap,
  });

  final String title;
  final String? imageUrl;
  final String? rating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageUrl != null && imageUrl!.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: imageUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const Icon(Icons.movie_rounded, size: 36),
                    )
                  else
                    Container(
                      color: context.colors.surfaceContainerHighest,
                      child: const Icon(Icons.movie_rounded, size: 36),
                    ),
                  if (rating != null && rating!.isNotEmpty && rating != '0')
                    PositionedDirectional(
                      top: 6,
                      end: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 12),
                            const SizedBox(width: 2),
                            Text(rating!, style: const TextStyle(color: Colors.white, fontSize: 10)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
