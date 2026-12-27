import 'package:flutter_test/flutter_test.dart';
import 'package:mediahub/core/utils/formatters.dart';

void main() {
  test('formats durations cleanly', () {
    expect(Formatters.duration(const Duration(seconds: 75)), '1:15');
    expect(Formatters.duration(const Duration(seconds: 3725)), '1:02:05');
    expect(Formatters.duration(null), '--:--');
  });

  test('formats bytes cleanly', () {
    expect(Formatters.bytes(512), '512 B');
    expect(Formatters.bytes(1536), '1.5 KB');
    expect(Formatters.bytes(1024 * 1024 * 2), '2.0 MB');
  });

  test('parses duration strings', () {
    expect(Formatters.parseDuration('1:30'), const Duration(seconds: 90));
    expect(Formatters.parseDuration('1:02:03'), const Duration(hours: 1, minutes: 2, seconds: 3));
    expect(Formatters.parseDuration('45'), const Duration(seconds: 45));
    expect(Formatters.parseDuration('bad'), isNull);
  });
}
