import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/data/database.dart';
import 'package:pos_system/services/sales/shift_service.dart';

void main() {
  late AppDatabase db;
  late LocalShiftService shifts;
  const tenantId = '11111111-1111-1111-1111-111111111111';

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    shifts = LocalShiftService(db,
        tenantId: tenantId, workstationId: 'ws-1', storeId: 'store-1');
  });

  tearDown(() => db.close());

  test('no current shift before one is opened', () async {
    expect(await shifts.current('cashier-1'), isNull);
  });

  test('open then current returns the server-shaped shift', () async {
    final id = await shifts.open('cashier-1', cashStartTiyin: 500000);
    final s = await shifts.current('cashier-1');
    expect(s, isNotNull);
    expect(s!['shift_id'], id);
    expect(s['shift_number'], 1);
    expect(s['cash_start_tiyin'], 500000);
    expect(s['expected_cash_tiyin'], 500000);
    expect(s['opened_at'], isA<String>());
    expect(await shifts.current('cashier-2'), isNull);
  });

  test('shift numbers count up per workstation and close ends the shift',
      () async {
    final first = await shifts.open('cashier-1');
    await shifts.close(first, cashEndTiyin: 0);
    expect(await shifts.current('cashier-1'), isNull);
    expect(await shifts.byId(first), isNull);

    final second = await shifts.open('cashier-1');
    final s = await shifts.byId(second);
    expect(s!['shift_number'], 2);
  });
}
