import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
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

  group('cash in and out', () {
    test('deposits and withdrawals move the expected cash', () async {
      final id = await shifts.open('cashier-1', cashStartTiyin: 500000);
      await shifts.cashMove(id, amountTiyin: 200000, deposit: true);
      await shifts.cashMove(id, amountTiyin: 50000, deposit: false);

      final s = await shifts.byId(id);
      expect(s!['total_deposits_tiyin'], 200000);
      expect(s['total_withdrawals_tiyin'], 50000);
      expect(s['expected_cash_tiyin'], 650000);
    });

    test('each move queues a shift update for the server', () async {
      final id = await shifts.open('cashier-1');
      await shifts.cashMove(id, amountTiyin: 10000, deposit: true);

      final rows = await (db.select(db.syncOutboxTable)
            ..where((o) => o.targetTable.equals('shifts') & o.op.equals('update')))
          .get();
      expect(rows, hasLength(1));
      final payload = jsonDecode(rows.single.payloadJson) as Map<String, dynamic>;
      expect(payload['id'], id);
      expect(payload['total_deposits_tiyin'], 10000);
    });

    test('rejects a zero or negative amount', () async {
      final id = await shifts.open('cashier-1');
      expect(() => shifts.cashMove(id, amountTiyin: 0, deposit: true),
          throwsArgumentError);
      expect(() => shifts.cashMove(id, amountTiyin: -5, deposit: false),
          throwsArgumentError);
    });

    test('refuses a withdrawal larger than the cash in the drawer', () async {
      final id = await shifts.open('cashier-1', cashStartTiyin: 10000);
      expect(() => shifts.cashMove(id, amountTiyin: 10001, deposit: false),
          throwsA(isA<StateError>()));
    });

    test('refuses a move on a closed shift', () async {
      final id = await shifts.open('cashier-1');
      await shifts.close(id);
      expect(() => shifts.cashMove(id, amountTiyin: 100, deposit: true),
          throwsA(isA<StateError>()));
    });
  });

  test('receipts lists the shift receipts in snake_case, oldest first',
      () async {
    final id = await shifts.open('cashier-1');
    final now = DateTime.now().toUtc();
    Future<void> add(String rid, int number, int total,
        {bool isReturn = false, int card = 0}) {
      return db.into(db.receiptsTable).insert(ReceiptsTableCompanion.insert(
            id: rid,
            tenantId: tenantId,
            workstationId: 'ws-1',
            shiftId: id,
            userId: 'cashier-1',
            receiptNumber: number,
            totalAmountTiyin: total,
            vatAmountTiyin: 0,
            cashAmountTiyin: Value(total - card),
            cardAmountTiyin: Value(card),
            isReturn: Value(isReturn),
            createdAt: now.add(Duration(seconds: number)),
            updatedAt: now,
          ));
    }

    await add('r-2', 2, 3000, isReturn: true);
    await add('r-1', 1, 10000, card: 4000);

    final list = await shifts.receipts(id);
    expect(list.map((r) => r['id']), ['r-1', 'r-2']);
    expect(list.first['receipt_number'], 1);
    expect(list.first['total_amount_tiyin'], 10000);
    expect(list.first['cash_amount_tiyin'], 6000);
    expect(list.first['card_amount_tiyin'], 4000);
    expect(list.first['is_return'], false);
    expect(list.last['is_return'], true);
  });
}
