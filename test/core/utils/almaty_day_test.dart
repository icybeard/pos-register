import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/core/utils/almaty_day.dart';

void main() {
  test('Almaty wall time is UTC+5 whatever the till time zone', () {
    // 21:30 UTC on 4 Dec is already 02:30 on 5 Dec in Almaty.
    final wall = almatyNow(DateTime.utc(2026, 12, 4, 21, 30));
    expect(almatyIso(almatyMidnight(wall)), '2026-12-05T00:00:00+05:00');
  });

  test('formats with the +05:00 offset the server expects', () {
    expect(almatyIso(DateTime(2026, 1, 9, 7, 5, 3)), '2026-01-09T07:05:03+05:00');
  });
}
