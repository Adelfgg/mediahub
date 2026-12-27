import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../audio/data/audio_handler.dart';
import '../../audio/domain/audio_track.dart';
import '../data/converter_repository.dart';
import '../domain/conversion_job.dart';
import 'conversion_queue_controller.dart';

class ConversionQueueScreen extends ConsumerWidget {
  const ConversionQueueScreen({super.key});

  Future<void> _playOutput(BuildContext context, WidgetRef ref, String path) async {
    final file = File(path);
    if (!file.existsSync()) return;
    final track = AudioTrack(
      id: 'file:${FileUtils.toRelative(path)}',
      uri: Uri.file(path).toString(),
      title: p.basenameWithoutExtension(path),
      duration: Duration.zero,
      sizeBytes: await file.length(),
      format: FileUtils.extensionOf(path),
      source: AudioTrackSource.converted,
      localPath: path,
    );
    await ref.read(audioHandlerProvider).playQueue([track]);
    if (context.mounted) context.push(Routes.nowPlaying);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final queue = ref.watch(conversionQueueControllerProvider);
    final controller = ref.read(conversionQueueControllerProvider.notifier);
    final history = ref.watch(conversionHistoryProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.conversionQueue),
        actions: [
          if (queue.jobs.any((j) => !j.isActive))
            TextButton(
              onPressed: controller.clearFinished,
              child: Text(l10n.clearFinished),
            ),
        ],
      ),
      body: queue.jobs.isEmpty && history.isEmpty
          ? EmptyState(
              icon: Icons.transform_rounded,
              title: l10n.noConversionsTitle,
              message: l10n.noConversionsMessage,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (queue.jobs.isNotEmpty) ...[
                  Text(
                    l10n.activeAndQueued,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final job in queue.jobs.reversed) ...[
                    _JobCard(
                      job: job,
                      onCancel: () => controller.cancelJob(job.id),
                      onRetry: () => controller.retryJob(job.id),
                      onRemove: () => controller.removeJob(job.id),
                      onPlay: job.outputPath == null
                          ? null
                          : () => _playOutput(context, ref, job.outputPath!),
                      onShare: job.outputPath == null
                          ? null
                          : () => SharePlus.instance.share(
                                ShareParams(files: [XFile(job.outputPath!)]),
                              ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 16),
                ],
                if (history.isNotEmpty) ...[
                  Row(
                    children: [
                      Text(
                        l10n.conversionHistory,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => ref.read(converterRepositoryProvider).clearHistory(),
                        child: Text(l10n.clear),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < history.length; i++) ...[
                          if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                          Builder(
                            builder: (_) {
                              final row = history[i];
                              final absPath = row.outputRelativePath == null
                                  ? null
                                  : FileUtils.resolve(row.outputRelativePath!);
                              final exists = absPath != null && File(absPath).existsSync();
                              return ListTile(
                                leading: Icon(
                                  row.status == 'completed'
                                      ? Icons.check_circle_outline_rounded
                                      : (row.status == 'cancelled'
                                          ? Icons.cancel_outlined
                                          : Icons.error_outline_rounded),
                                  color: row.status == 'completed'
                                      ? Colors.green
                                      : (row.status == 'failed'
                                          ? context.colors.error
                                          : context.colors.onSurfaceVariant),
                                ),
                                title: Text(row.sourceName, maxLines: 1, overflow: TextOverflow.ellipsis),
                                subtitle: Text(
                                  [
                                    row.format.toUpperCase(),
                                    if (row.bitrateKbps != null) '${row.bitrateKbps} kbps',
                                    Formatters.dateTime(row.createdAt, context.localeName),
                                  ].join(' • '),
                                ),
                                trailing: exists
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.play_arrow_rounded),
                                            onPressed: () => _playOutput(context, ref, absPath),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.share_rounded, size: 20),
                                            onPressed: () => SharePlus.instance.share(
                                              ShareParams(files: [XFile(absPath)]),
                                            ),
                                          ),
                                        ],
                                      )
                                    : null,
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  l10n.savedInFilesHint,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ],
            ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.job,
    required this.onCancel,
    required this.onRetry,
    required this.onRemove,
    this.onPlay,
    this.onShare,
  });

  final ConversionJob job;
  final VoidCallback onCancel;
  final VoidCallback onRetry;
  final VoidCallback onRemove;
  final VoidCallback? onPlay;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statusLabel = switch (job.status) {
      ConversionStatus.queued => l10n.statusQueued,
      ConversionStatus.downloading => l10n.statusDownloading,
      ConversionStatus.converting => l10n.statusConverting,
      ConversionStatus.completed => l10n.statusCompleted,
      ConversionStatus.failed => l10n.statusFailed,
      ConversionStatus.cancelled => l10n.statusCancelled,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    job.source.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (job.isActive)
                  TextButton(onPressed: onCancel, child: Text(l10n.cancel))
                else if (job.status == ConversionStatus.failed)
                  TextButton(onPressed: onRetry, child: Text(l10n.retry))
                else if (job.status == ConversionStatus.cancelled)
                  IconButton(icon: const Icon(Icons.close_rounded, size: 18), onPressed: onRemove),
              ],
            ),
            Text(
              '${job.options.summaryLabel} • $statusLabel',
              style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            if (job.isActive) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(value: job.progress > 0 ? job.progress : null),
              const SizedBox(height: 4),
              Text('${(job.progress * 100).round()}%', style: context.textTheme.labelSmall),
            ],
            if (job.status == ConversionStatus.failed && job.errorMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                job.errorMessage!,
                style: context.textTheme.bodySmall?.copyWith(color: context.colors.error),
              ),
            ],
            if (job.status == ConversionStatus.completed && onPlay != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  FilledButton.tonalIcon(
                    onPressed: onPlay,
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(l10n.openInAudio),
                  ),
                  const SizedBox(width: 8),
                  if (onShare != null)
                    OutlinedButton.icon(
                      onPressed: onShare,
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: Text(l10n.share),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
