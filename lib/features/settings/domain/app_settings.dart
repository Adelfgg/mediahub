import 'package:flutter/material.dart';

import '../../converter/domain/audio_format.dart';

/// Persisted user preferences.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.localeCode,
    this.defaultFormat = AudioFormat.m4a,
    this.defaultBitrateKbps = 192,
    this.defaultSampleRate = 44100,
    this.copyStreamWhenPossible = true,
    this.defaultPlaybackSpeed = 1.0,
    this.hardwareDecoder = true,
    this.xtreamLiveExtension = 'm3u8',
    this.autoReconnectLive = true,
    this.hapticsEnabled = true,
  });

  final ThemeMode themeMode;

  /// `null` follows system locale; `'en'` or `'ar'` overrides it.
  final String? localeCode;
  final AudioFormat defaultFormat;
  final int defaultBitrateKbps;
  final int defaultSampleRate;
  final bool copyStreamWhenPossible;
  final double defaultPlaybackSpeed;
  final bool hardwareDecoder;

  /// `'m3u8'` or `'ts'` for Xtream live TV URLs.
  final String xtreamLiveExtension;
  final bool autoReconnectLive;
  final bool hapticsEnabled;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? localeCode,
    bool clearLocale = false,
    AudioFormat? defaultFormat,
    int? defaultBitrateKbps,
    int? defaultSampleRate,
    bool? copyStreamWhenPossible,
    double? defaultPlaybackSpeed,
    bool? hardwareDecoder,
    String? xtreamLiveExtension,
    bool? autoReconnectLive,
    bool? hapticsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
      defaultFormat: defaultFormat ?? this.defaultFormat,
      defaultBitrateKbps: defaultBitrateKbps ?? this.defaultBitrateKbps,
      defaultSampleRate: defaultSampleRate ?? this.defaultSampleRate,
      copyStreamWhenPossible: copyStreamWhenPossible ?? this.copyStreamWhenPossible,
      defaultPlaybackSpeed: defaultPlaybackSpeed ?? this.defaultPlaybackSpeed,
      hardwareDecoder: hardwareDecoder ?? this.hardwareDecoder,
      xtreamLiveExtension: xtreamLiveExtension ?? this.xtreamLiveExtension,
      autoReconnectLive: autoReconnectLive ?? this.autoReconnectLive,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
