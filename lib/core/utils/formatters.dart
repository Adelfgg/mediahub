import 'package:intl/intl.dart';

/// Human-readable formatting helpers.
abstract final class Formatters {
  /// 75s -> "1:15", 3725s -> "1:02:05".
  static String duration(Duration? d) {
    if (d == null || d.isNegative) return '--:--';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    final mm = h > 0 ? m.toString().padLeft(2, '0') : m.toString();
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }

  static String durationMs(int? ms) => duration(ms == null ? null : Duration(milliseconds: ms));

  /// 1536 -> "1.5 KB".
  static String bytes(int? bytes, {int decimals = 1}) {
    if (bytes == null || bytes <= 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${value.toStringAsFixed(unit == 0 ? 0 : decimals)} ${units[unit]}';
  }

  static String date(DateTime? date, String locale) {
    if (date == null) return '';
    return DateFormat.yMMMd(locale).format(date.toLocal());
  }

  static String dateTime(DateTime? date, String locale) {
    if (date == null) return '';
    return DateFormat.yMMMd(locale).add_Hm().format(date.toLocal());
  }

  /// Parses "hh:mm:ss", "mm:ss" or plain seconds. Returns null if invalid.
  static Duration? parseDuration(String input) {
    final text = input.trim();
    if (text.isEmpty) return null;
    final parts = text.split(':');
    if (parts.length > 3) return null;
    var seconds = 0.0;
    for (final part in parts) {
      final v = double.tryParse(part);
      if (v == null || v < 0) return null;
      seconds = seconds * 60 + v;
    }
    return Duration(milliseconds: (seconds * 1000).round());
  }
}
