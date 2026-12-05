import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/data/database.dart';
import 'package:pos_system/data/repositories/shift_repository.dart';
import 'package:pos_system/data/repositories/stock_movement_repository.dart';
import 'package:pos_system/services/sales/return_service.dart';
import 'package:pos_system/services/sales/sales_service.dart';

void main() {
  const tenantId = '11111111-1111-1111-1111-111111111111';
  const deviceId = 'register-test';
  const workstationId = 'ws-1';
  const cashierId = 'cashier-1';
  const storeId = '22222222-2222-2222-2222-222222222222';

  late AppDatabase db;
  late ShiftRepository shifts;
  late StockMovementRepository stock;
  late DriftSalesService sales;
  late ReturnService returns;
  late String shiftId;

  SalesLineInput coke(int qty) => SalesLineInput(
        productId: 'prod-coke',
        productName: 'Coca-Cola 0.5L',
        isWeighted: false,
        quantity: qty,
        unitPriceTiyin: 25000,
        itemTotalTiyin: 25000 * qty,
        unit: 'pcs',
      );

  const bread = SalesLineInput(
    productId: 'prod-bread',
    productName: 'Хлеб',
    isWeighted: true,
    weightGrams: 350,
    unitPriceTiyin: 80000,
    itemTotalTiyin: 28000,
    unit: 'kg',
  );

  Future<String> sell(List<SalesLineInput> lines, {int discount = 0, int debt = 0, String? clientId}) async {
    final gross = lines.fold<int>(0, (s, l) => s + l.itemTotalTiyin);
    final total = gross - discount;
    final r = await sales.completeSale(SalesCompletionInput(
      shiftId: shiftId,
      cashierId: cashierId,
      paymentType: debt > 0 ? 'debt' : 'cash',
      lines: lines,
      subtotalTiyin: gross,
      discountTiyin: discount,
      totalTiyin: total,
      vatAmountTiyin: 0,
      cashAmountTiyin: debt > 0 ? 0 : total,
      debtAmountTiyin: debt,
      clientId: clientId,
    ));
    return r.receiptId;
  }

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    shifts = ShiftRepository(db, tenantId: tenantId);
    stock = StockMovementRepository(db, tenantId: tenantId, deviceId: deviceId);
    sales = DriftSalesService(db,
        tenantId: tenantId, deviceId: deviceId, workstationId: workstationId, storeId: storeId);
    returns = ReturnService(db, tenantId: tenantId, sales: sales);
    shiftId = await shifts.open(
      workstationId: workstationId,
      userId: cashierId,
      shiftNumber: 1,
      cashStartTiyin: 0,
    );
  });

  tearDown(() async => db.close());

  test('finds a sale by its number and by its id', () async {
    final id = await sell([coke(2)]);

    final byNumber = await returns.find('1', currentShiftId: shiftId);
    final byId = await returns.find(id);

    expect(byNumber.receipt.id, id);
    expect(byId.receipt.id, id);
    expect(byNumber.lines.single.remainingUnits, 2);
  });

  test('an unknown receipt is refused as not found', () async {
    expect(
      () => returns.find('999', currentShiftId: shiftId),
      throwsA(isA<ReturnRefused>().having((e) => e.reason, 'reason', ReturnRefusal.notFound)),
    );
  });

  test('a partial return writes a return receipt, puts stock back and leaves the rest', () async {
    await sell([coke(3)]);
    final found = await returns.find('1', currentShiftId: shiftId);
    final itemId = found.lines.single.item.id;

    final returnId = await returns.refund(
      original: found,
      unitsByItemId: {itemId: 2},
      shiftId: shiftId,
      cashierId: cashierId,
    );

    final ret = await (db.select(db.receiptsTable)..where((r) => r.id.equals(returnId))).getSingle();
    expect(ret.isReturn, isTrue);
    expect(ret.refundForReceiptId, found.receipt.id);
    expect(ret.totalAmountTiyin, 50000);
    expect(await stock.quantityOnHand('prod-coke', storeId: storeId), -1);

    final shift = await shifts.currentOpenById(shiftId);
    expect(shift.returnCount, 1);
    expect(shift.totalReturnsTiyin, 50000);

    final again = await returns.find('1', currentShiftId: shiftId);
    expect(again.lines.single.remainingUnits, 1);
    expect(
      () => returns.refund(original: again, unitsByItemId: {itemId: 2}, shiftId: shiftId, cashierId: cashierId),
      throwsA(isA<ReturnRefused>().having((e) => e.reason, 'reason', ReturnRefusal.tooMuch)),
    );
  });

  test('weighted lines go back whole, and the receipt discount is shared out', () async {
    // 75 000 coke + 28 000 bread, 10 300 off the receipt → paid 92 700.
    await sell([coke(3), bread], discount: 10300);
    final found = await returns.find('1', currentShiftId: shiftId);
    final breadLine = found.lines.firstWhere((l) => l.isWeighted);

    expect(
      () => returns.refund(
          original: found, unitsByItemId: {breadLine.item.id: 100}, shiftId: shiftId, cashierId: cashierId),
      throwsA(isA<ReturnRefused>().having((e) => e.reason, 'reason', ReturnRefusal.tooMuch)),
    );

    // 28 000 less its share of the discount: 28 000 × 10 300 / 103 000 = 2 800.
    expect(found.refundTiyin({breadLine.item.id: 350}), 25200);
  });

  test('a return larger than the cash in the drawer is refused', () async {
    await sell([coke(2)]);
    await shifts.recordCashMove(shiftId, amountTiyin: 40000, deposit: false);
    final found = await returns.find('1', currentShiftId: shiftId);

    expect(
      () => returns.refund(
          original: found,
          unitsByItemId: {found.lines.single.item.id: 2},
          shiftId: shiftId,
          cashierId: cashierId),
      throwsA(isA<ReturnRefused>().having((e) => e.reason, 'reason', ReturnRefusal.notEnoughCash)),
    );
  });

  test('a credit sale carries the client and a debt id; a cash sale has neither', () async {
    final credit = await sell([coke(1)], debt: 25000, clientId: 'client-1');
    final cash = await sell([coke(1)]);

    final rows = {for (final r in await db.select(db.receiptsTable).get()) r.id: r};
    expect(rows[credit]!.clientId, 'client-1');
    expect(rows[credit]!.debtId, isNotNull);
    expect(rows[cash]!.debtId, isNull);
  });

  test('a credit sale is refused: it is settled through Долги', () async {
    await sell([coke(1)], debt: 25000, clientId: 'client-1');

    expect(
      () => returns.find('1', currentShiftId: shiftId),
      throwsA(isA<ReturnRefused>().having((e) => e.reason, 'reason', ReturnRefusal.creditSale)),
    );
  });
}
