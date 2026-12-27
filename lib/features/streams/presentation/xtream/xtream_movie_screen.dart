import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../player/domain/player_media.dart';
import '../../data/m3u_repository.dart';
import '../../data/xtream_repository.dart';
import '../../domain/stream_models.dart';

class XtreamMovieScreen extends ConsumerStatefulWidget {
  const XtreamMovieScreen({
    super.key,
    required this.accountId,
    required this.streamId,
  });

  final String accountId;
  final int streamId;

  @override
  ConsumerState<XtreamMovieScreen> createState() => _XtreamMovieScreenState();
}

class _XtreamMovieScreenState extends ConsumerState<XtreamMovieScreen> {
  XtreamAccount? _account;
  XtreamVodDetail? _detail;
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
      final detail = await repo.getVodInfo(acc, widget.streamId);
      if (!mounted) return;
      setState(() {
        _account = acc;
        _detail = detail;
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

    return Scaffold(
      appBar: AppBar(title: Text(detail?.name ?? l10n.movies)),
      body: _loading
          ? const LoadingView()
          : _error != null || detail == null || acc == null
              ? ErrorView(error: _error ?? 'Not found', onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.only(bottom: 32),
                  children: [
                    if (detail.backdrop != null || detail.poster != null)
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: CachedNetworkImage(
                          imageUrl: detail.backdrop ?? detail.poster!,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            detail.name,
                            style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (detail.rating != null && detail.rating != '0')
                                Chip(label: Text('${l10n.rating}: ${detail.rating}')),
                              if (detail.duration != null) Chip(label: Text(detail.duration!)),
                              if (detail.releaseDate != null) Chip(label: Text(detail.releaseDate!)),
                              if (detail.genre != null) Chip(label: Text(detail.genre!)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                              onPressed: () {
                                final url = acc.movieUrl(detail.streamId, detail.containerExtension);
                                ref.read(m3uRepositoryProvider).recordRecent(
                                      url: url,
                                      name: detail.name,
                                      logo: detail.poster,
                                      isLive: false,
                                    );
                                context.push(
                                  Routes.player,
                                  extra: PlayerMedia.network(
                                    url,
                                    title: detail.name,
                                    isLive: false,
                                    artworkUrl: detail.poster,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(l10n.play),
                            ),
                          ),
                          if (detail.plot != null) ...[
                            const SizedBox(height: 16),
                            Text(detail.plot!, style: context.textTheme.bodyLarge),
                          ],
                          if (detail.director != null) ...[
                            const SizedBox(height: 14),
                            Text('${l10n.director}: ${detail.director}',
                                style: context.textTheme.bodyMedium),
                          ],
                          if (detail.cast != null) ...[
                            const SizedBox(height: 8),
                            Text('${l10n.cast}: ${detail.cast}',
                                style: context.textTheme.bodyMedium),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
