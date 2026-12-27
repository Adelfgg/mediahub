import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/converter_repository.dart';
import '../data/native_audio_exporter.dart';
import '../domain/audio_format.dart';
import '../domain/conversion_source.dart';
import 'conversion_queue_controller.dart';

class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key, required this.sources});

  final List<ConversionSource> sources;

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  late AudioFormat _format;
  late int _bitrateKbps;
  late int _sampleRate;
  late bool _copyStreamIfAac;
  bool _preserveMetadata = true;

  bool _trimEnabled = false;
  double _trimStartSec = 0;
  double _trimEndSec = 0;
  Duration _totalDuration = Duration.zero;
  AudioProbeResult? _probe;

  late final TextEditingController _nameController;
  late final TextEditingController _startController;
  late final TextEditingController _endController;

  bool get _isBatch => widget.sources.length > 1;

  @override
  void initState() {
    super.initState();
    final defaults = ref.read(settingsControllerProvider);
    _format = defaults.defaultFormat;
    _bitrateKbps = defaults.defaultBitrateKbps;
    _sampleRate = defaults.defaultSampleRate;
    _copyStreamIfAac = defaults.copyStreamWhenPossible;

    final first = widget.sources.first;
    _nameController = TextEditingController(
      text: FileUtils.baseNameWithoutExtension(first.title),
    );
    _totalDuration = first.duration;
    _trimEndSec = _totalDuration.inSeconds.toDouble();
    _startController = TextEditingController(text: '0:00');
    _endController = TextEditingController(text: Formatters.duration(_totalDuration));

    if (!_isBatch && first.localPath != null) {
      _probeLocal(first.localPath!);
    }
  }

  Future<void> _probeLocal(String path) async {
    final result = await ref.read(converterRepositoryProvider).probe(path);
    if (!mounted || result == null) return;
    setState(() {
      _probe = result;
      if (result.durationMs > 0 && _totalDuration == Duration.zero) {
        _totalDuration = result.duration;
        _trimEndSec = _totalDuration.inSeconds.toDouble();
        _endController.text = Formatters.duration(_totalDuration);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  void _start() {
    Haptics.medium();
    Duration? trimStart;
    Duration? trimEnd;
    if (!_isBatch && _trimEnabled) {
      trimStart = Formatters.parseDuration(_startController.text);
      trimEnd = Formatters.parseDuration(_endController.text);
      if (trimStart != null && trimEnd != null && trimEnd <= trimStart) {
        trimEnd = null;
      }
    }

    final options = ConversionOptions(
      format: _format,
      bitrateKbps: _bitrateKbps,
      sampleRate: _sampleRate,
      copyStreamIfAac: _copyStreamIfAac,
      trimStart: trimStart,
      trimEnd: trimEnd,
      customOutputName: _isBatch ? null : _nameController.text.trim(),
      preserveMetadata: _preserveMetadata,
    );

    ref.read(conversionQueueControllerProvider.notifier).enqueue(widget.sources, options);
    context.pushReplacement(Routes.conversionQueue);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canCopyStream = _format == AudioFormat.m4a || _format == AudioFormat.aac;
    final qualityDisabled = canCopyStream && _copyStreamIfAac && (_probe == null || _probe!.isAac);
    final useNative = _format == AudioFormat.m4a &&
        ((canCopyStream && _copyStreamIfAac) || (_bitrateKbps == 192 && _sampleRate == 44100));
    final maxSec = _totalDuration.inSeconds.toDouble();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.converterTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: context.colors.primaryContainer,
                child: Icon(
                  _isBatch ? Icons.video_library_rounded : Icons.movie_rounded,
                  color: context.colors.onPrimaryContainer,
                ),
              ),
              title: Text(
                _isBatch ? l10n.convertingBatch(widget.sources.length) : widget.sources.first.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                _probe?.audioCodec != null
                    ? l10n.sourceCodecDetected(_probe!.audioCodec!.toUpperCase())
                    : (_totalDuration > Duration.zero ? Formatters.duration(_totalDuration) : l10n.savedInFilesHint),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Format selection
          Text(l10n.outputFormat, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AudioFormat.values.map((f) {
              return ChoiceChip(
                label: Text(f.label),
                selected: _format == f,
                onSelected: (_) {
                  Haptics.selection();
                  setState(() => _format = f);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                useNative ? Icons.bolt_rounded : Icons.tune_rounded,
                size: 16,
                color: context.colors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                useNative ? l10n.engineNative : l10n.engineFfmpeg,
                style: context.textTheme.labelMedium?.copyWith(color: context.colors.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Copy stream switch
          if (canCopyStream)
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.flash_on_rounded),
                title: Text(l10n.copyStreamLabel),
                subtitle: Text(l10n.copyStreamHint),
                value: _copyStreamIfAac,
                onChanged: (v) => setState(() => _copyStreamIfAac = v),
              ),
            ),
          const SizedBox(height: 12),

          // Bitrate presets
          if (_format.supportsBitrate) ...[
            Text(l10n.bitrate, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kBitratePresets.map((b) {
                return ChoiceChip(
                  label: Text('$b kbps'),
                  selected: _bitrateKbps == b,
                  onSelected: qualityDisabled ? null : (_) => setState(() => _bitrateKbps = b),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // Sample rate
          if (_format.supportsSampleRate) ...[
            Text(l10n.sampleRate, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: kSampleRatePresets
                  .map(
                    (sr) => ButtonSegment(
                      value: sr,
                      label: Text('${(sr / 1000).toStringAsFixed(sr % 1000 == 0 ? 0 : 1)} kHz'),
                    ),
                  )
                  .toList(),
              selected: {_format == AudioFormat.opus ? 48000 : _sampleRate},
              onSelectionChanged: (qualityDisabled || _format == AudioFormat.opus)
                  ? null
                  : (s) => setState(() => _sampleRate = s.first),
            ),
            const SizedBox(height: 16),
          ],

          // Trim section (single video only)
          if (!_isBatch) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.content_cut_rounded),
                      title: Text(l10n.trimSection),
                      value: _trimEnabled,
                      onChanged: (v) => setState(() => _trimEnabled = v),
                    ),
                    if (_trimEnabled) ...[
                      if (maxSec > 1)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: RangeSlider(
                            min: 0,
                            max: maxSec,
                            values: RangeValues(
                              _trimStartSec.clamp(0, maxSec),
                              _trimEndSec.clamp(_trimStartSec.clamp(0, maxSec), maxSec),
                            ),
                            onChanged: (v) {
                              setState(() {
                                _trimStartSec = v.start;
                                _trimEndSec = v.end;
                                _startController.text =
                                    Formatters.duration(Duration(seconds: v.start.round()));
                                _endController.text =
                                    Formatters.duration(Duration(seconds: v.end.round()));
                              });
                            },
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _startController,
                                decoration: InputDecoration(labelText: l10n.trimStart),
                                keyboardType: TextInputType.datetime,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _endController,
                                decoration: InputDecoration(labelText: l10n.trimEnd),
                                keyboardType: TextInputType.datetime,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.outputFileName,
                suffixText: '.${_format.extension}',
                prefixIcon: const Icon(Icons.drive_file_rename_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
          ],

          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.perm_media_outlined),
              title: Text(l10n.preserveMetadata),
              value: _preserveMetadata,
              onChanged: (v) => setState(() => _preserveMetadata = v),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Icon(Icons.folder_outlined, size: 16, color: context.colors.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.savedInFilesHint,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: _start,
            icon: const Icon(Icons.play_circle_filled_rounded),
            label: Text(
              _isBatch ? l10n.addToQueue(widget.sources.length) : l10n.startConversion,
            ),
          ),
        ),
      ),
    );
  }
}
