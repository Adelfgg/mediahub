import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/empty_state.dart';
import '../../player/domain/player_media.dart';
import '../data/m3u_repository.dart';
import 'streams_controller.dart';

class StreamsScreen extends ConsumerWidget {
  const StreamsScreen({super.key});

  Future<void> _showAddM3uSheet(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.addM3uTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.link_rounded),
              title: Text(l10n.playlistFromUrl),
              onTap: () {
                Navigator.pop(ctx);
                _showM3uUrlDialog(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_open_rounded),
              title: Text(l10n.playlistFromFile),
              onTap: () async {
                Navigator.pop(ctx);
                final picked = await FilePicker.pickFile(
                  type: FileType.custom,
                  allowedExtensions: AppConstants.playlistExtensions.toList(),
                );
                if (picked?.path == null || !context.mounted) return;
                await _runWithProgress(
                  context,
                  l10n.parsingPlaylist,
                  () => ref.read(m3uRepositoryProvider).importFromFile(picked!.path!),
                  (id) => context.push(Routes.m3uPlaylist(id)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showM3uUrlDialog(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final nameCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    final uaCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addM3uTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: l10n.streamTitleOptional)),
              const SizedBox(height: 10),
              TextField(
                controller: urlCtrl,
                decoration: InputDecoration(labelText: l10n.playlistUrl, hintText: 'http://.../list.m3u'),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 10),
              TextField(controller: uaCtrl, decoration: InputDecoration(labelText: l10n.userAgent)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.add)),
        ],
      ),
    );
    final name = nameCtrl.text;
    final url = urlCtrl.text;
    final ua = uaCtrl.text;
    nameCtrl.dispose();
    urlCtrl.dispose();
    uaCtrl.dispose();

    if (ok == true && url.trim().isNotEmpty && context.mounted) {
      await _runWithProgress(
        context,
        l10n.parsingPlaylist,
        () => ref.read(m3uRepositoryProvider).importFromUrl(name, url, userAgent: ua),
        (id) => context.push(Routes.m3uPlaylist(id)),
      );
    }
  }

  Future<void> _showAddXtreamDialog(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final labelCtrl = TextEditingController();
    final serverCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addXtreamTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: labelCtrl, decoration: InputDecoration(labelText: l10n.accountLabel)),
              const SizedBox(height: 10),
              TextField(
                controller: serverCtrl,
                decoration: InputDecoration(labelText: l10n.serverUrl),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 10),
              TextField(controller: userCtrl, decoration: InputDecoration(labelText: l10n.username)),
              const SizedBox(height: 10),
              TextField(
                controller: passCtrl,
                decoration: InputDecoration(labelText: l10n.password),
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.save)),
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

    if (ok == true && server.trim().isNotEmpty && user.trim().isNotEmpty && context.mounted) {
      try {
        final account = await ref.read(xtreamAccountsProvider.notifier).addAccount(
              serverUrl: server,
              username: user,
              password: pass,
              label: label,
            );
        if (context.mounted) context.push(Routes.xtreamHome(account.id));
      } catch (e) {
        if (context.mounted) context.showSnack('${l10n.loginFailed} (${AppException.from(e).message})');
      }
    }
  }

  Future<void> _runWithProgress<T>(
    BuildContext context,
    String label,
    Future<T> Function() task,
    void Function(T result) onDone,
  ) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator.adaptive(),
            const SizedBox(width: 20),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    );
    try {
      final result = await task();
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      if (context.mounted) onDone(result);
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        context.showSnack(AppException.from(e).message);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final playlists = ref.watch(m3uPlaylistsProvider).value ?? const [];
    final accounts = ref.watch(xtreamAccountsProvider).value ?? const [];
    final favorites = ref.watch(favoriteChannelsProvider).value ?? const [];
    final recents = ref.watch(recentChannelsProvider).value ?? const [];
    final isEmpty = playlists.isEmpty && accounts.isEmpty && favorites.isEmpty && recents.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navStreams)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quick actions
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.link_rounded,
                  title: l10n.openUrlTitle,
                  onTap: () => context.push(Routes.openUrl),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.playlist_add_rounded,
                  title: l10n.addM3uTitle,
                  onTap: () => _showAddM3uSheet(context, ref),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.tv_rounded,
                  title: l10n.addXtreamTitle,
                  onTap: () => _showAddXtreamDialog(context, ref),
                ),
              ),
            ],
          ),

          if (isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: Icons.live_tv_rounded,
                title: l10n.noStreamsYetTitle,
                message: l10n.noStreamsYetMessage,
              ),
            ),

          if (favorites.isNotEmpty) ...[
            _SectionLabel(l10n.favorites),
            SizedBox(
              height: 106,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: favorites.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final f = favorites[i];
                  return _ChannelChipCard(
                    name: f.name,
                    logo: f.logo,
                    onTap: () {
                      Haptics.selection();
                      final headers = M3uRepository.decodeHeaders(f.headersJson);
                      ref.read(m3uRepositoryProvider).recordRecent(
                            url: f.url,
                            name: f.name,
                            logo: f.logo,
                            headers: headers,
                            isLive: f.isLive,
                          );
                      context.push(
                        Routes.player,
                        extra: PlayerMedia.network(
                          f.url,
                          title: f.name,
                          headers: headers,
                          isLive: f.isLive,
                          artworkUrl: f.logo,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],

          if (accounts.isNotEmpty) ...[
            _SectionLabel(l10n.xtreamAccounts),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < accounts.length; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                    Builder(
                      builder: (_) {
                        final acc = accounts[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: context.colors.primaryContainer,
                            child: Icon(Icons.dns_rounded, color: context.colors.onPrimaryContainer),
                          ),
                          title: Text(acc.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            [
                              if (acc.status != null) l10n.accountStatus(acc.status!),
                              acc.expDate != null
                                  ? l10n.expiresOn(Formatters.date(acc.expDate, context.localeName))
                                  : l10n.noExpiry,
                            ].join(' • '),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => ref.read(xtreamAccountsProvider.notifier).deleteAccount(acc.id),
                          ),
                          onTap: () => context.push(Routes.xtreamHome(acc.id)),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],

          if (playlists.isNotEmpty) ...[
            _SectionLabel(l10n.m3uPlaylists),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < playlists.length; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                    Builder(
                      builder: (_) {
                        final pl = playlists[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: context.colors.secondaryContainer,
                            child: Icon(Icons.playlist_play_rounded,
                                color: context.colors.onSecondaryContainer),
                          ),
                          title: Text(pl.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${l10n.channelsCount(pl.channelCount)} • ${Formatters.date(pl.updatedAt, context.localeName)}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (action) async {
                              final repo = ref.read(m3uRepositoryProvider);
                              if (action == 'refresh') {
                                await _runWithProgress(
                                  context,
                                  l10n.parsingPlaylist,
                                  () => repo.refreshPlaylist(pl.id),
                                  (count) => context.showSnack(l10n.playlistUpdated(count)),
                                );
                              } else if (action == 'delete') {
                                await repo.deletePlaylist(pl.id);
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(value: 'refresh', child: Text(l10n.refresh)),
                              PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                            ],
                          ),
                          onTap: () => context.push(Routes.m3uPlaylist(pl.id)),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],

          if (recents.isNotEmpty) ...[
            _SectionLabel(l10n.recentlyWatched),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < recents.length; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                    Builder(
                      builder: (_) {
                        final r = recents[i];
                        return ListTile(
                          leading: _LogoBox(url: r.logo),
                          title: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(Formatters.dateTime(r.watchedAt, context.localeName)),
                          trailing: const Icon(Icons.play_arrow_rounded),
                          onTap: () {
                            final headers = M3uRepository.decodeHeaders(r.headersJson);
                            context.push(
                              Routes.player,
                              extra: PlayerMedia.network(
                                r.url,
                                title: r.name,
                                headers: headers,
                                isLive: r.isLive,
                                artworkUrl: r.logo,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
      child: Text(
        text,
        style: context.textTheme.labelLarge?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: context.colors.primary, size: 28),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelChipCard extends StatelessWidget {
  const _ChannelChipCard({required this.name, this.logo, required this.onTap});
  final String name;
  final String? logo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LogoBox(url: logo, size: 44),
                const SizedBox(height: 8),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoBox extends StatelessWidget {
  const _LogoBox({this.url, this.size = 40});
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: size,
        height: size,
        color: context.colors.surfaceContainerHighest,
        child: (url != null && url!.isNotEmpty)
            ? CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.contain,
                errorWidget: (_, _, _) => const Icon(Icons.tv_rounded, size: 20),
              )
            : const Icon(Icons.tv_rounded, size: 20),
      ),
    );
  }
}
