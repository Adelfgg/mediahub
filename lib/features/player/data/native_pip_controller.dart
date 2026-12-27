import 'package:flutter/services.dart';

class NativePipController {
  NativePipController(int viewId)
      : _channel = MethodChannel('com.mediahub/native_pip_$viewId');

  final MethodChannel _channel;

  Future<void> startPip() => _channel.invokeMethod<void>('startPip');
  Future<void> stopPip() => _channel.invokeMethod<void>('stopPip');
  Future<void> play() => _channel.invokeMethod<void>('play');
  Future<void> pause() => _channel.invokeMethod<void>('pause');
  Future<void> seekToMs(int ms) =>
      _channel.invokeMethod<void>('seekTo', {'positionMs': ms});
  Future<void> setRate(double rate) =>
      _channel.invokeMethod<void>('setRate', {'rate': rate});
  Future<int> getCurrentPositionMs() async {
    return (await _channel.invokeMethod<int>('getPositionMs')) ?? 0;
  }
}
