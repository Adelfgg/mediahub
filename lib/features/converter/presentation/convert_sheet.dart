import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/settings_provider.dart';
import '../domain/conversion_job.dart';
import 'converter_queue_provider.dart';

class ConvertVideoSheet extends ConsumerStatefulWidget {
  const ConvertVideoSheet({
    super.key,
    required this.sourcePath,
    required this.sourceName,
    required this.totalDuration,
  });

  final String sourcePath;
  final String sourceName;
  final Duration totalDuration;

  static Future<void> show(
    BuildContext context, {
    required String sourcePath,
    required String sourceName,
    required Duration totalDuration,
  }) {
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.88,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: ConvertVideoSheet(
            sourcePath: sourcePath,
            sourceName: sourceName,
            totalDuration: totalDuration,
          ),
        ),
      ),
    );
  }

  @override
  ConsumerState<ConvertVideoSheet> createState() => _ConvertVideoSheetState();
}

class _ConvertVideoSheetState extends ConsumerState<ConvertVideoSheet> {
  late AudioOutputFormat _format;
  late int _bitrateKbps;
  late int _sampleRateHz;
  bool _copyStream = false;
  bool _sourceIsAac = false;
  late TextEditingController _nameController;
  double _trimStartSec = 0;
  double _trimEndSec = 0;

  @override
  void initState() {
    super.initState();
    final defaults = ref.read(settingsControllerProvider);
    _format = defaults.defaultFormat;
    _bitrateKbps = defaults.defaultBitrateKbps;
    _sampleRateHz = defaults.defaultSampleRateHz;
    _nameController = TextEditingController(
      text: p.basenameWithoutExtension(widget.sourceName),
    );
    final maxSec = widget.totalDuration.inSeconds.toDouble();
    _trimStartSec = 0;
    _trimEndSec = maxSec > 0 ? maxSec : 0;
    _probeAac();
  }

  Future<void> _probeAac() async {
    final isAac = await ref
        .read(ffmpegConverterProvider)
        .isSourceAudioAac(widget.sourcePath);
    if (mounted) {
      setState(() => _sourceIsAac = isAac);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final queue = ref.watch(converterQueueProvider);
    final maxSec = widget.totalDuration.inSeconds.toDouble();
    final canCopy = _sourceIsAac &&
        (_format == AudioOutputFormat.m4a || _format == AudioOutputFormat.aac);
    final theme = CupertinoTheme.of(context);

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        middle: Text(l10n.converterTitle),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ),
      child: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          children: [
            CupertinoListSection.insetGrouped(
              header: Text(l10n.outputFilename.toUpperCase()),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoTextField(
                          controller: _nameController,
                          placeholder: l10n.outputFilename,
                          decoration: null,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                      Text(
                        '.${_format.extension}',
                        style: TextStyle(
                          color: AppTheme.secondaryLabel(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: Text(l10n.outputFormat.toUpperCase()),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AudioOutputFormat.values.map((fmt) {
                      final selected = _format == fmt;
                      return _IosSelectChip(
                        label: fmt.label,
                        selected: selected,
                        onTap: () => setState(() {
                          _format = fmt;
                          if (fmt != AudioOutputFormat.m4a &&
                              fmt != AudioOutputFormat.aac) {
                            _copyStream = false;
                          }
                        }),
                      );
                    }).toList(),
                  ),
                ),
                if (canCopy)
                  CupertinoListTile.notched(
                    title: Text(l10n.copyStream),
                    trailing: CupertinoSwitch(
                      value: _copyStream,
                      onChanged: (v) => setState(() => _copyStream = v),
                    ),
                  ),
              ],
            ),
            if (!_copyStream &&
                _format != AudioOutputFormat.wav &&
                _format != AudioOutputFormat.flac)
              CupertinoListSection.insetGrouped(
                header: Text('${l10n.bitrate.toUpperCase()} · $_bitrateKbps KBPS'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ConversionOptions.supportedBitrates.map((b) {
                        return _IosSelectChip(
                          label: '$b kbps',
                          selected: _bitrateKbps == b,
                          onTap: () => setState(() => _bitrateKbps = b),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            if (!_copyStream && _format != AudioOutputFormat.opus)
              CupertinoListSection.insetGrouped(
                header: Text(l10n.sampleRate.toUpperCase()),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: CupertinoSlidingSegmentedControl<int>(
                      groupValue: _sampleRateHz,
                      children: {
                        for (final sr in ConversionOptions.supportedSampleRates)
                          sr: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text('${(sr / 1000).toStringAsFixed(1)} kHz'),
                          ),
                      },
                      onValueChanged: (sr) {
                        if (sr != null) setState(() => _sampleRateHz = sr);
                      },
                    ),
                  ),
                ],
              ),
            if (maxSec > 2)
              CupertinoListSection.insetGrouped(
                header: Text(
                  '${l10n.trimRange.toUpperCase()} · ${Formatters.duration(Duration(seconds: _trimStartSec.round()))} — ${Formatters.duration(Duration(seconds: _trimEndSec.round()))}',
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: Text(
                            Formatters.duration(
                              Duration(seconds: _trimStartSec.round()),
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.secondaryLabel(context),
                            ),
                          ),
                        ),
                        Expanded(
                          child: CupertinoSlider(
                            value: _trimStartSec,
                            min: 0,
                            max: maxSec,
                            onChanged: (v) {
                              if (v < _trimEndSec - 1) {
                                setState(() => _trimStartSec = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: Text(
                            Formatters.duration(
                              Duration(seconds: _trimEndSec.round()),
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.secondaryLabel(context),
                            ),
                          ),
                        ),
                        Expanded(
                          child: CupertinoSlider(
                            value: _trimEndSec,
                            min: 0,
                            max: maxSec,
                            onChanged: (v) {
                              if (v > _trimStartSec + 1) {
                                setState(() => _trimEndSec = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: CupertinoButton.filled(
                borderRadius: BorderRadius.circular(14),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  final trimmed = maxSec > 2 &&
                      (_trimStartSec > 0 || _trimEndSec < maxSec);
                  ref.read(converterQueueProvider.notifier).enqueue(
                        sourcePath: widget.sourcePath,
                        sourceName: widget.sourceName,
                        totalDuration: widget.totalDuration,
                        options: ConversionOptions(
                          format: _format,
                          bitrateKbps: _bitrateKbps,
                          sampleRateHz: _sampleRateHz,
                          copyStreamIfCompatible: _copyStream,
                          trimStart: trimmed
                              ? Duration(seconds: _trimStartSec.round())
                              : null,
                          trimEnd: trimmed
                              ? Duration(seconds: _trimEndSec.round())
                              : null,
                          outputFileName: _nameController.text.trim(),
                        ),
                      );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(CupertinoIcons.music_note_2, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      l10n.addToQueue,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (queue.isNotEmpty)
              CupertinoListSection.insetGrouped(
                header: Text(l10n.conversionQueue.toUpperCase()),
                children: queue.reversed.take(5).map((job) {
                  return CupertinoListTile.notched(
                    title: Text(
                      '${job.options.outputFileName}.${job.options.format.extension}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: job.status == ConversionStatus.running
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: SizedBox(
                                height: 4,
                                child: Stack(
                                  children: [
                                    Container(
                                      color: AppTheme.tertiaryFill(context),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: job.progress.clamp(0.03, 1.0),
                                      child: Container(color: theme.primaryColor),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : Text(
                            job.status == ConversionStatus.completed
                                ? l10n.conversionDone
                                : (job.errorMessage ?? job.status.name),
                          ),
                    trailing: job.isActive
                        ? CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => ref
                                .read(converterQueueProvider.notifier)
                                .cancelJob(job.id),
                            child: const Icon(
                              CupertinoIcons.xmark_circle_fill,
                              color: CupertinoColors.systemRed,
                              size: 22,
                            ),
                          )
                        : (job.outputPath != null
                            ? CupertinoButton(
                                padding: EdgeInsets.zero,
                                onPressed: () => Share.shareXFiles(
                                  [XFile(job.outputPath!)],
                                ),
                                child: const Icon(
                                  CupertinoIcons.share,
                                  size: 21,
                                ),
                              )
                            : null),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _IosSelectChip extends StatelessWidget {
  const _IosSelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? primary : AppTheme.tertiaryFill(context),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? CupertinoColors.white : AppTheme.label(context),
          ),
        ),
      ),
    );
  }
}
