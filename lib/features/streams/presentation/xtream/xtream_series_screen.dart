import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../player/domain/player_media.dart';
import '../../data/m3u_repository.dart';
import '../../data/xtream_repository.dart';
import '../../domain/stream_models.dart';

class XtreamSeriesScreen extends ConsumerStatefulWidget {
  const XtreamSeriesScreen({
    super.key,
    required this.accountId,
    required this.seriesId,
  });

  final String accountId;
  final int seriesId;

  @override
  ConsumerState<XtreamSeriesScreen> createState() => _XtreamSeriesScreenState();
}

class _XtreamSeriesScreenState extends ConsumerState<XtreamSeriesScreen> {
  XtreamAccount? _account;
  XtreamSeriesDetail? _detail;
  String? _selectedSeason;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(xtreamRepositoryProvider);
      final acc = await repo.getAccount(widget.accountId);
      if (acc == null) throw StateError('Account not found');
      final detail = await repo.getSeriesInfo(acc, widget.seriesId);
      final sortedKeys = detail.seasons.keys.toList()
        ..sort((a, b) => (int.tryParse(a) ?? 0).compareTo(int.tryParse(b) ?? 0));
      if (!mounted) return;
      setState(() {
        _account = acc;
        _detail = detail;
        _selectedSeason = sortedKeys.isNotEmpty ? sortedKeys.first : null;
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
    final detail = _detail;
    final acc = _account;

    final seasonKeys = (detail?.seasons.keys.toList() ?? const [])
      ..sort((a, b) => (int.tryParse(a) ?? 0).compareTo(int.tryParse(b) ?? 0));
    final episodes = _selectedSeason != null
        ? (detail?.seasons[_selectedSeason!] ?? const <XtreamEpisode>[])
        : const <XtreamEpisode>[];

    return Scaffold(
      appBar: AppBar(title: Text(detail?.name ?? l10n.series)),
      body: _loading
          ? const LoadingView()
          : _error != null || detail == null || acc == null
              ? ErrorView(error: _error ?? 'Not found', onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.only(bottom: 32),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (detail.cover != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: detail.cover!,
                                width: 100,
                                height: 148,
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) => const SizedBox(width: 100, height: 148),
                              ),
                            ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.name,
                                  style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                if (detail.genre != null) ...[
                                  const SizedBox(height: 6),
                                  Text(detail.genre!,
                                      style: context.textTheme.bodySmall?.copyWith(
                                          color: context.colors.onSurfaceVariant)),
                                ],
                                if (detail.rating != null && detail.rating != '0') ...[
                                  const SizedBox(height: 6),
                                  Text('${l10n.rating}: ${detail.rating}',
                                      style: context.textTheme.bodySmall),
                                ],
                                if (detail.plot != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    detail.plot!,
                                    maxLines: 5,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (seasonKeys.isNotEmpty)
                      SizedBox(
                        height: 46,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: seasonKeys.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final key = seasonKeys[i];
                            return ChoiceChip(
                              label: Text(l10n.seasonLabel(key)),
                              selected: _selectedSeason == key,
                              onSelected: (_) {
                                Haptics.selection();
                                setState(() => _selectedSeason = key);
                              },
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 8),
                    for (final ep in episodes)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: context.colors.primaryContainer,
                          child: Text('${ep.episodeNum}'),
                        ),
                        title: Text(ep.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: ep.duration != null || ep.plot != null
                            ? Text(
                                [ep.duration, ep.plot].whereType<String>().join(' • '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        trailing: const Icon(Icons.play_arrow_rounded),
                        onTap: () {
                          final url = acc.seriesEpisodeUrl(ep.id, ep.containerExtension);
                          ref.read(m3uRepositoryProvider).recordRecent(
                                url: url,
                                name: '${detail.name} - ${ep.title}',
                                logo: ep.cover ?? detail.cover,
                                isLive: false,
                              );
                          context.push(
                            Routes.player,
                            extra: PlayerMedia.network(
                              url,
                              title: '${detail.name} — ${ep.title}',
                              isLive: false,
                              artworkUrl: ep.cover ?? detail.cover,
                            ),
                          );
                        },
                      ),
                  ],
                ),
    );
  }
}
