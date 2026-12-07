import 'package:flutter_test/flutter_test.dart';

import 'package:giwifi_ua_switcher/common/formatting.dart';

void main() {
  test('日志时间固定宽度补零', () {
    final time = DateTime(2026, 3, 7, 9, 5, 4);
    expect(formatLogTime(time), '03-07 09:05:04');
  });

  test('时钟只保留时分秒', () {
    final time = DateTime(2026, 12, 31, 23, 59, 0);
    expect(formatClock(time), '23:59:00');
  });
}
