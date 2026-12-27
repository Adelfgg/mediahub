import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../player/domain/player_media.dart';
import '../data/m3u_repository.dart';
import 'streams_controller.dart';

class OpenUrlScreen extends ConsumerStatefulWidget {
  const OpenUrlScreen({super.key});

  @override
  ConsumerState<OpenUrlScreen> createState() => _OpenUrlScreenState();
}

class _OpenUrlScreenState extends ConsumerState<OpenUrlScreen> {
  final _urlCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _uaCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  bool _isLive = true;

  @override
  void dispose() {
    _urlCtrl.dispose();
    _titleCtrl.dispose();
    _uaCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _play({
    String? overrideUrl,
    String? overrideTitle,
    Map<String, String>? overrideHeaders,
  }) async {
    final url = (overrideUrl ?? _urlCtrl.text).trim();
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https' && uri.scheme != 'rtsp' && uri.scheme != 'rtmp')) {
      context.showSnack(context.l10n.invalidUrl);
      return;
    }

    final headers = <String, String>{...?overrideHeaders};
    if (overrideHeaders == null) {
      if (_uaCtrl.text.trim().isNotEmpty) headers['User-Agent'] = _uaCtrl.text.trim();
      if (_refCtrl.text.trim().isNotEmpty) headers['Referer'] = _refCtrl.text.trim();
    }

    final title = (overrideTitle ?? _titleCtrl.text).trim().isNotEmpty
        ? (overrideTitle ?? _titleCtrl.text).trim()
        : uri.host;

    final repo = ref.read(m3uRepositoryProvider);
    await repo.recordUrlHistory(url: url, title: title, headers: headers);
    await repo.recordRecent(url: url, name: title, headers: headers, isLive: _isLive);

    if (!mounted) return;
    context.push(
      Routes.player,
      extra: PlayerMedia.network(url, title: title, headers: headers, isLive: _isLive),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = ref.watch(urlHistoryProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.openUrlTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _urlCtrl,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: l10n.streamUrl,
              hintText: 'https://example.com/stream.m3u8',
              prefixIcon: const Icon(Icons.link_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              labelText: l10n.streamTitleOptional,
              prefixIcon: const Icon(Icons.title_rounded),
            ),
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            title: Text(l10n.customHeaders),
            tilePadding: const EdgeInsets.symmetric(horizontal: 4),
            children: [
              TextField(
                controller: _uaCtrl,
                decoration: InputDecoration(labelText: l10n.userAgent),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _refCtrl,
                decoration: InputDecoration(labelText: l10n.referrer),
              ),
              const SizedBox(height: 8),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.liveStreamToggle),
            value: _isLive,
            onChanged: (v) => setState(() => _isLive = v),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            onPressed: _play,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.playStream),
          ),
          if (history.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text(
              l10n.urlHistory,
              style: context.textTheme.labelLarge?.copyWith(
                color: context.colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < history.length; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                    Builder(
                      builder: (_) {
                        final h = history[i];
                        return ListTile(
                          title: Text(h.title ?? h.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            '${h.url}\n${Formatters.dateTime(h.openedAt, context.localeName)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, size: 20),
                            onPressed: () => ref.read(m3uRepositoryProvider).deleteUrlHistory(h.id),
                          ),
                          onTap: () => _play(
                            overrideUrl: h.url,
                            overrideTitle: h.title,
                            overrideHeaders: M3uRepository.decodeHeaders(h.headersJson),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
