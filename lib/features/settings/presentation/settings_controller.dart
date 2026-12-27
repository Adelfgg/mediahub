import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../../converter/domain/audio_format.dart';
import '../domain/app_settings.dart';

part 'settings_controller.g.dart';

abstract final class _Keys {
  static const themeMode = 'settings.themeMode';
  static const localeCode = 'settings.localeCode';
  static const defaultFormat = 'settings.defaultFormat';
  static const defaultBitrate = 'settings.defaultBitrate';
  static const defaultSampleRate = 'settings.defaultSampleRate';
  static const copyStream = 'settings.copyStream';
  static const defaultSpeed = 'settings.defaultSpeed';
  static const hwDecoder = 'settings.hwDecoder';
  static const xtreamExt = 'settings.xtreamExt';
  static const autoReconnect = 'settings.autoReconnect';
  static const haptics = 'settings.haptics';
}

@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final themeIndex = prefs.getInt(_Keys.themeMode);
    final themeMode = themeIndex != null && themeIndex >= 0 && themeIndex < ThemeMode.values.length
        ? ThemeMode.values[themeIndex]
        : ThemeMode.dark;

    return AppSettings(
      themeMode: themeMode,
      localeCode: prefs.getString(_Keys.localeCode),
      defaultFormat: AudioFormat.fromName(prefs.getString(_Keys.defaultFormat)),
      defaultBitrateKbps: prefs.getInt(_Keys.defaultBitrate) ?? 192,
      defaultSampleRate: prefs.getInt(_Keys.defaultSampleRate) ?? 44100,
      copyStreamWhenPossible: prefs.getBool(_Keys.copyStream) ?? true,
      defaultPlaybackSpeed: prefs.getDouble(_Keys.defaultSpeed) ?? 1.0,
      hardwareDecoder: prefs.getBool(_Keys.hwDecoder) ?? true,
      xtreamLiveExtension: prefs.getString(_Keys.xtreamExt) ?? 'm3u8',
      autoReconnectLive: prefs.getBool(_Keys.autoReconnect) ?? true,
      hapticsEnabled: prefs.getBool(_Keys.haptics) ?? true,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(_Keys.themeMode, mode.index);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setLocaleCode(String? code) async {
    if (code == null) {
      await _prefs.remove(_Keys.localeCode);
      state = state.copyWith(clearLocale: true);
    } else {
      await _prefs.setString(_Keys.localeCode, code);
      state = state.copyWith(localeCode: code);
    }
  }

  Future<void> setDefaultFormat(AudioFormat format) async {
    await _prefs.setString(_Keys.defaultFormat, format.name);
    state = state.copyWith(defaultFormat: format);
  }

  Future<void> setDefaultBitrate(int kbps) async {
    await _prefs.setInt(_Keys.defaultBitrate, kbps);
    state = state.copyWith(defaultBitrateKbps: kbps);
  }

  Future<void> setDefaultSampleRate(int hz) async {
    await _prefs.setInt(_Keys.defaultSampleRate, hz);
    state = state.copyWith(defaultSampleRate: hz);
  }

  Future<void> setCopyStream(bool value) async {
    await _prefs.setBool(_Keys.copyStream, value);
    state = state.copyWith(copyStreamWhenPossible: value);
  }

  Future<void> setDefaultPlaybackSpeed(double speed) async {
    await _prefs.setDouble(_Keys.defaultSpeed, speed);
    state = state.copyWith(defaultPlaybackSpeed: speed);
  }

  Future<void> setHardwareDecoder(bool value) async {
    await _prefs.setBool(_Keys.hwDecoder, value);
    state = state.copyWith(hardwareDecoder: value);
  }

  Future<void> setXtreamLiveExtension(String ext) async {
    await _prefs.setString(_Keys.xtreamExt, ext);
    state = state.copyWith(xtreamLiveExtension: ext);
  }

  Future<void> setAutoReconnectLive(bool value) async {
    await _prefs.setBool(_Keys.autoReconnect, value);
    state = state.copyWith(autoReconnectLive: value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    await _prefs.setBool(_Keys.haptics, value);
    state = state.copyWith(hapticsEnabled: value);
  }
}
