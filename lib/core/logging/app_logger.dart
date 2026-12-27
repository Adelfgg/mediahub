import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Central logger. Keeps the last [_maxEntries] lines in memory so they can be
/// shown/copied from Settings → About (useful when debugging on a sideloaded device).
final class AppLogger {
  AppLogger._();

  static const _maxEntries = 500;
  static final ListQueue<String> _buffer = ListQueue<String>();

  static final Logger _logger = Logger(
    filter: ProductionFilter(),
    level: kReleaseMode ? Level.info : Level.debug,
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 6, lineLength: 100, colors: false),
    output: _BufferedOutput(),
  );

  static List<String> get recentLines => List.unmodifiable(_buffer);

  static void d(String message) => _logger.d(message);
  static void i(String message) => _logger.i(message);
  static void w(String message, [Object? error, StackTrace? stack]) =>
      _logger.w(message, error: error, stackTrace: stack);
  static void e(String message, [Object? error, StackTrace? stack]) =>
      _logger.e(message, error: error, stackTrace: stack);

  static void _add(String line) {
    _buffer.addLast(line);
    while (_buffer.length > _maxEntries) {
      _buffer.removeFirst();
    }
  }
}

class _BufferedOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    for (final line in event.lines) {
      AppLogger._add(line);
      debugPrint(line);
    }
  }
}
