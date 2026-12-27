import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../converter/domain/audio_format.dart';
import 'settings_controller.dart';

class _StorageStats {
  const _StorageStats({
    required this.converted,
    required this.importedAudio,
    required this.importedVideos,
    required this.cache,
  });

  final int converted;
  final int importedAudio;
  final int importedVideos;
  final int cache;

  int get total => converted + importedAudio + importedVideos + cache;
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  _StorageStats? _storage;
  String _version = '';
  bool _loadingStorage = true;

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    setState(() => _loadingStorage = true);
    try {
      final tempDir = await getTemporaryDirectory();
      final results = await Future.wait<int>([
        FileUtils.directorySize(FileUtils.convertedDir),
        FileUtils.directorySize(FileUtils.importedAudioDir),
        FileUtils.directorySize(FileUtils.importedVideosDir),
        FileUtils.directorySize(tempDir),
      ]);
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        _storage = _StorageStats(
          converted: results[0],
          importedAudio: results[1],
          importedVideos: results[2],
          cache: results[3],
        );
        _version = '${info.version} (${info.buildNumber})';
        _loadingStorage = false;
      });
    } catch (e, st) {
      AppLogger.w('Failed to load settings metadata', e, st);
      if (mounted) setState(() => _loadingStorage = false);
    }
  }

  Future<void> _clearCache() async {
    final l10n = context.l10n;
    await Haptics.medium();
    final tempDir = await getTemporaryDirectory();
    await FileUtils.clearDirectory(tempDir);
    await FileUtils.clearDirectory(FileUtils.artworkDir);
    final inbox = Directory('${tempDir.path}/MediaHubInbox');
    if (inbox.existsSync()) {
      await FileUtils.clearDirectory(inbox);
    }
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    if (mounted) context.showSnack(l10n.cacheCleared);
    await _loadInfo();
  }

  void _showLogsSheet() {
    final l10n = context.l10n;
    final lines = AppLogger.recentLines.reversed.toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, controller) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(l10n.viewLogs, style: ctx.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: AppLogger.recentLines.join('\n')));
                      ctx.showSnack(l10n.copied);
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(l10n.copy),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: lines.isEmpty
                  ? Center(child: Text(l10n.noLogsYet))
                  : ListView.builder(
                      controller: controller,
                      padding: const EdgeInsets.all(12),
                      itemCount: lines.length,
                      itemBuilder: (_, i) => SelectableText(
                        lines[i],
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLimitationsSheet() {
    final l10n = context.l10n;
    final items = [
      l10n.limitationDrm,
      l10n.limitationSandbox,
      l10n.limitationPip,
      l10n.limitationSideload,
      l10n.limitationIcloud,
    ];
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.iosLimitations,
                style: ctx.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, size: 18, color: ctx.colors.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item, style: ctx.textTheme.bodyMedium)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _SectionHeader(l10n.appearanceSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l10n.theme),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                        ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                        ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (s) {
                        Haptics.selection();
                        controller.setThemeMode(s.first);
                      },
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(l10n.language),
                  trailing: DropdownButton<String?>(
                    value: settings.localeCode,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.languageSystem)),
                      const DropdownMenuItem(value: 'en', child: Text('English')),
                      const DropdownMenuItem(value: 'ar', child: Text('العربية')),
                    ],
                    onChanged: (v) {
                      Haptics.selection();
                      controller.setLocaleCode(v);
                    },
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: Text(l10n.hapticFeedback),
                  value: settings.hapticsEnabled,
                  onChanged: controller.setHapticsEnabled,
                ),
              ],
            ),
          ),

          _SectionHeader(l10n.converterDefaultsSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.audiotrack_outlined),
                  title: Text(l10n.defaultFormat),
                  trailing: DropdownButton<AudioFormat>(
                    value: settings.defaultFormat,
                    underline: const SizedBox.shrink(),
                    items: AudioFormat.values
                        .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) controller.setDefaultFormat(v);
                    },
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.high_quality_outlined),
                  title: Text(l10n.defaultBitrate),
                  trailing: DropdownButton<int>(
                    value: settings.defaultBitrateKbps,
                    underline: const SizedBox.shrink(),
                    items: kBitratePresets
                        .map((b) => DropdownMenuItem(value: b, child: Text('$b kbps')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) controller.setDefaultBitrate(v);
                    },
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.graphic_eq_rounded),
                  title: Text(l10n.defaultSampleRate),
                  trailing: DropdownButton<int>(
                    value: settings.defaultSampleRate,
                    underline: const SizedBox.shrink(),
                    items: kSampleRatePresets
                        .map(
                          (sr) => DropdownMenuItem(
                            value: sr,
                            child: Text('${(sr / 1000).toStringAsFixed(sr % 1000 == 0 ? 0 : 1)} kHz'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) controller.setDefaultSampleRate(v);
                    },
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.bolt_rounded),
                  title: Text(l10n.copyStreamDefault),
                  value: settings.copyStreamWhenPossible,
                  onChanged: controller.setCopyStream,
                ),
              ],
            ),
          ),

          _SectionHeader(l10n.playerDefaultsSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.speed_rounded),
                  title: Text(l10n.defaultSpeed),
                  trailing: DropdownButton<double>(
                    value: AppConstants.playbackSpeeds.contains(settings.defaultPlaybackSpeed)
                        ? settings.defaultPlaybackSpeed
                        : 1.0,
                    underline: const SizedBox.shrink(),
                    items: AppConstants.playbackSpeeds
                        .map((s) => DropdownMenuItem(value: s, child: Text('${s}x')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) controller.setDefaultPlaybackSpeed(v);
                    },
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.memory_rounded),
                  title: Text(l10n.hardwareDecoder),
                  subtitle: Text(l10n.hardwareDecoderHint),
                  value: settings.hardwareDecoder,
                  onChanged: controller.setHardwareDecoder,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.autorenew_rounded),
                  title: Text(l10n.autoReconnectLive),
                  value: settings.autoReconnectLive,
                  onChanged: controller.setAutoReconnectLive,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.live_tv_rounded),
                  title: Text(l10n.xtreamLiveFormat),
                  trailing: DropdownButton<String>(
                    value: settings.xtreamLiveExtension,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'm3u8', child: Text('HLS (.m3u8)')),
                      DropdownMenuItem(value: 'ts', child: Text('MPEG-TS (.ts)')),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.setXtreamLiveExtension(v);
                    },
                  ),
                ),
              ],
            ),
          ),

          _SectionHeader(l10n.storageSection),
          Card(
            child: Column(
              children: [
                if (_loadingStorage)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  )
                else if (_storage != null) ...[
                  _StorageRow(label: l10n.storageConverted, bytes: _storage!.converted),
                  _StorageRow(label: l10n.storageImportedAudio, bytes: _storage!.importedAudio),
                  _StorageRow(label: l10n.storageImportedVideos, bytes: _storage!.importedVideos),
                  _StorageRow(label: l10n.storageCache, bytes: _storage!.cache),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _StorageRow(label: l10n.storageTotal, bytes: _storage!.total, bold: true),
                ],
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(Icons.cleaning_services_rounded, color: context.colors.primary),
                  title: Text(l10n.clearCache),
                  subtitle: Text(l10n.clearCacheHint),
                  onTap: _clearCache,
                ),
              ],
            ),
          ),

          _SectionHeader(l10n.aboutSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.apps_rounded),
                  title: Text(l10n.appTitle),
                  subtitle: Text(_version.isEmpty ? '1.0.0' : _version),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.article_outlined),
                  title: Text(l10n.viewLogs),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _showLogsSheet,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text(l10n.iosLimitations),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _showLimitationsSheet,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: context.textTheme.labelLarge?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StorageRow extends StatelessWidget {
  const _StorageRow({required this.label, required this.bytes, this.bold = false});
  final String label;
  final int bytes;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)
        : context.textTheme.bodyMedium;
    return ListTile(
      dense: true,
      title: Text(label, style: style),
      trailing: Text(Formatters.bytes(bytes), style: style),
    );
  }
}
