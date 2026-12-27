import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../converter/domain/conversion_job.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.locale = const Locale('en'),
    this.defaultFormat = AudioOutputFormat.m4a,
    this.defaultBitrateKbps = 192,
    this.defaultSampleRateHz = 44100,
    this.defaultPlaybackSpeed = 1.0,
    this.hardwareDecoder = true,
    this.autoDetectSubtitles = true,
    this.subtitleFontSize = 24.0,
    this.subtitleTextColorValue = 0xFFFFFFFF,
    this.subtitleBgOpacity = 0.62,
    this.subtitleBold = false,
    this.subtitleBottomPadding = 28.0,
    this.subtitleDelaySeconds = 0.0,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final AudioOutputFormat defaultFormat;
  final int defaultBitrateKbps;
  final int defaultSampleRateHz;
  final double defaultPlaybackSpeed;
  final bool hardwareDecoder;
  final bool autoDetectSubtitles;
  final double subtitleFontSize;
  final int subtitleTextColorValue;
  final double subtitleBgOpacity;
  final bool subtitleBold;
  final double subtitleBottomPadding;
  final double subtitleDelaySeconds;

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    AudioOutputFormat? defaultFormat,
    int? defaultBitrateKbps,
    int? defaultSampleRateHz,
    double? defaultPlaybackSpeed,
    bool? hardwareDecoder,
    bool? autoDetectSubtitles,
    double? subtitleFontSize,
    int? subtitleTextColorValue,
    double? subtitleBgOpacity,
    bool? subtitleBold,
    double? subtitleBottomPadding,
    double? subtitleDelaySeconds,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      defaultFormat: defaultFormat ?? this.defaultFormat,
      defaultBitrateKbps: defaultBitrateKbps ?? this.defaultBitrateKbps,
      defaultSampleRateHz: defaultSampleRateHz ?? this.defaultSampleRateHz,
      defaultPlaybackSpeed: defaultPlaybackSpeed ?? this.defaultPlaybackSpeed,
      hardwareDecoder: hardwareDecoder ?? this.hardwareDecoder,
      autoDetectSubtitles: autoDetectSubtitles ?? this.autoDetectSubtitles,
      subtitleFontSize: subtitleFontSize ?? this.subtitleFontSize,
      subtitleTextColorValue:
          subtitleTextColorValue ?? this.subtitleTextColorValue,
      subtitleBgOpacity: subtitleBgOpacity ?? this.subtitleBgOpacity,
      subtitleBold: subtitleBold ?? this.subtitleBold,
      subtitleBottomPadding:
          subtitleBottomPadding ?? this.subtitleBottomPadding,
      subtitleDelaySeconds: subtitleDelaySeconds ?? this.subtitleDelaySeconds,
    );
  }
}

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static AppSettings _load(SharedPreferences p) {
    final themeIdx = p.getInt('theme_mode') ?? ThemeMode.dark.index;
    final lang = p.getString('locale_code') ?? 'en';
    final fmtName = p.getString('default_format') ?? AudioOutputFormat.m4a.name;
    final fmt = AudioOutputFormat.values.firstWhere(
      (e) => e.name == fmtName,
      orElse: () => AudioOutputFormat.m4a,
    );
    return AppSettings(
      themeMode: ThemeMode.values[themeIdx.clamp(0, ThemeMode.values.length - 1)],
      locale: Locale(lang),
      defaultFormat: fmt,
      defaultBitrateKbps: p.getInt('default_bitrate') ?? 192,
      defaultSampleRateHz: p.getInt('default_sample_rate') ?? 44100,
      defaultPlaybackSpeed: p.getDouble('default_speed') ?? 1.0,
      hardwareDecoder: p.getBool('hardware_decoder') ?? true,
      autoDetectSubtitles: p.getBool('sub_auto_detect') ?? true,
      subtitleFontSize: (p.getDouble('sub_font_size') ?? 24.0).clamp(14.0, 44.0),
      subtitleTextColorValue: p.getInt('sub_text_color') ?? 0xFFFFFFFF,
      subtitleBgOpacity: (p.getDouble('sub_bg_opacity') ?? 0.62).clamp(0.0, 1.0),
      subtitleBold: p.getBool('sub_bold') ?? false,
      subtitleBottomPadding:
          (p.getDouble('sub_bottom_padding') ?? 28.0).clamp(8.0, 120.0),
      subtitleDelaySeconds:
          (p.getDouble('sub_delay_sec') ?? 0.0).clamp(-10.0, 10.0),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setInt('theme_mode', mode.index);
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _prefs.setString('locale_code', locale.languageCode);
  }

  Future<void> setDefaultFormat(AudioOutputFormat format) async {
    state = state.copyWith(defaultFormat: format);
    await _prefs.setString('default_format', format.name);
  }

  Future<void> setDefaultBitrate(int kbps) async {
    state = state.copyWith(defaultBitrateKbps: kbps);
    await _prefs.setInt('default_bitrate', kbps);
  }

  Future<void> setDefaultSampleRate(int hz) async {
    state = state.copyWith(defaultSampleRateHz: hz);
    await _prefs.setInt('default_sample_rate', hz);
  }

  Future<void> setDefaultPlaybackSpeed(double speed) async {
    state = state.copyWith(defaultPlaybackSpeed: speed);
    await _prefs.setDouble('default_speed', speed);
  }

  Future<void> setHardwareDecoder(bool enabled) async {
    state = state.copyWith(hardwareDecoder: enabled);
    await _prefs.setBool('hardware_decoder', enabled);
  }

  Future<void> setAutoDetectSubtitles(bool enabled) async {
    state = state.copyWith(autoDetectSubtitles: enabled);
    await _prefs.setBool('sub_auto_detect', enabled);
  }

  Future<void> setSubtitleFontSize(double size) async {
    final clamped = size.clamp(14.0, 44.0);
    state = state.copyWith(subtitleFontSize: clamped);
    await _prefs.setDouble('sub_font_size', clamped);
  }

  Future<void> setSubtitleTextColor(int colorValue) async {
    state = state.copyWith(subtitleTextColorValue: colorValue);
    await _prefs.setInt('sub_text_color', colorValue);
  }

  Future<void> setSubtitleBgOpacity(double opacity) async {
    final clamped = opacity.clamp(0.0, 1.0);
    state = state.copyWith(subtitleBgOpacity: clamped);
    await _prefs.setDouble('sub_bg_opacity', clamped);
  }

  Future<void> setSubtitleBold(bool bold) async {
    state = state.copyWith(subtitleBold: bold);
    await _prefs.setBool('sub_bold', bold);
  }

  Future<void> setSubtitleBottomPadding(double padding) async {
    final clamped = padding.clamp(8.0, 120.0);
    state = state.copyWith(subtitleBottomPadding: clamped);
    await _prefs.setDouble('sub_bottom_padding', clamped);
  }

  Future<void> setSubtitleDelaySeconds(double seconds) async {
    final clamped = seconds.clamp(-10.0, 10.0);
    state = state.copyWith(subtitleDelaySeconds: clamped);
    await _prefs.setDouble('sub_delay_sec', clamped);
  }

  Future<void> resetSubtitleStyle() async {
    state = state.copyWith(
      autoDetectSubtitles: true,
      subtitleFontSize: 24.0,
      subtitleTextColorValue: 0xFFFFFFFF,
      subtitleBgOpacity: 0.62,
      subtitleBold: false,
      subtitleBottomPadding: 28.0,
      subtitleDelaySeconds: 0.0,
    );
    await Future.wait([
      _prefs.setBool('sub_auto_detect', true),
      _prefs.setDouble('sub_font_size', 24.0),
      _prefs.setInt('sub_text_color', 0xFFFFFFFF),
      _prefs.setDouble('sub_bg_opacity', 0.62),
      _prefs.setBool('sub_bold', false),
      _prefs.setDouble('sub_bottom_padding', 28.0),
      _prefs.setDouble('sub_delay_sec', 0.0),
    ]);
  }
}

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) {
  return SettingsController(ref.watch(sharedPreferencesProvider));
});
