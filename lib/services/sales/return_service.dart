import 'package:drift/drift.dart';

import '../../core/utils/money.dart';
import '../../data/database.dart';
import '../../data/repositories/shift_repository.dart';
import 'sales_service.dart';

/// Why a return could not be made. The screen maps each to a plain message.
enum ReturnRefusal {
  notFound,
  creditSale,
  nothingPicked,
  tooMuch,
  notEnoughCash,
}

class ReturnRefused implements Exception {
  const ReturnRefused(this.reason);
  final ReturnRefusal reason;

  @override
  String toString() => 'ReturnRefused($reason)';
}

/// One line of the original receipt, with how much of it is still returnable.
///
/// Units: pieces for piece goods, grams for weighted goods. Weighted lines are
/// returned whole (the remaining weight) — a till has no way to weigh "half a
/// return".
class ReturnableLine {
  const ReturnableLine({
    required this.item,
    required this.returnedUnits,
    required this.returnedTiyin,
  });

  final ReceiptItemRow item;
  final int returnedUnits;
  final int returnedTiyin;

  bool get isWeighted => item.weightGrams != null && item.weightGrams! > 0;
  int get soldUnits => isWeighted ? item.weightGrams! : item.quantity;
  int get remainingUnits => (soldUnits - returnedUnits).clamp(0, soldUnits);

  /// Line money for returning [units] of what is left. The last return of a
  /// line takes whatever money is left, so rounding never strands a tiyin.
  int lineTiyinFor(int units) {
    if (units <= 0) return 0;
    if (units >= remainingUnits) return item.itemTotalTiyin - returnedTiyin;
    return item.itemTotalTiyin * units ~/ soldUnits;
  }
}

class ReturnableReceipt {
  const ReturnableReceipt({required this.receipt, required this.lines});
  final ReceiptRow receipt;
  final List<ReturnableLine> lines;

  bool get hasAnythingLeft => lines.any((l) => l.remainingUnits > 0);

  /// Sum of the item totals before the receipt-level discount.
  int get itemsTiyin => lines.fold(0, (s, l) => s + l.item.itemTotalTiyin);

  /// Money handed back for these lines: their line money, less their share of
  /// the receipt-level discount («Скидка» on the whole cart).
  int refundTiyin(Map<String, int> unitsByItemId) {
    var gross = 0;
    for (final l in lines) {
      gross += l.lineTiyinFor(unitsByItemId[l.item.id] ?? 0);
    }
    final discount = receipt.discountAmountTiyin;
    if (discount <= 0 || itemsTiyin <= 0) return gross;
    return gross - gross * discount ~/ itemsTiyin;
  }
}

/// Returns against a receipt this till sold. Offline-first like sales: the
/// original is read from the local database and the return is written as a
/// new receipt (`is_return`, `refund_for_receipt_id`) through [SalesService],
/// which puts the stock back and queues everything for the server.
///
/// Money goes back in cash from the drawer, so a return larger than the cash
/// the drawer should hold is refused.
class ReturnService {
  ReturnService(
    this._db, {
    required String tenantId,
    required SalesService sales,
  })  : _tenantId = tenantId,
        _sales = sales,
        _shifts = ShiftRepository(_db, tenantId: tenantId);

  final AppDatabase _db;
  final String _tenantId;
  final SalesService _sales;
  final ShiftRepository _shifts;

  /// How far back a receipt number is looked up when it isn't in this shift.
  static const lookback = Duration(days: 30);

  static final _uuid = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      caseSensitive: false);

  /// Find a sale by its id (QR on the slip) or its printed number. A number is
  /// matched in the current shift first, then the most recent sale with that
  /// number in the last [lookback].
  Future<ReturnableReceipt> find(String query, {String? currentShiftId}) async {
    final q = query.trim().replaceFirst('№', '').trim();
    ReceiptRow? receipt;
    if (_uuid.hasMatch(q)) {
      receipt = await (_db.select(_db.receiptsTable)
            ..where((r) =>
                r.tenantId.equals(_tenantId) &
                r.id.equals(q.toLowerCase()) &
                r.isReturn.equals(false)))
          .getSingleOrNull();
    } else if (int.tryParse(q) case final number?) {
      final since = DateTime.now().toUtc().subtract(lookback);
      final candidates = await (_db.select(_db.receiptsTable)
            ..where((r) =>
                r.tenantId.equals(_tenantId) &
                r.receiptNumber.equals(number) &
                r.isReturn.equals(false) &
                r.createdAt.isBiggerOrEqualValue(since))
            ..orderBy([(r) => OrderingTerm.desc(r.createdAt)]))
          .get();
      receipt = candidates.where((r) => r.shiftId == currentShiftId).firstOrNull ??
          candidates.firstOrNull;
    }
    if (receipt == null) throw const ReturnRefused(ReturnRefusal.notFound);
    if (receipt.debtAmountTiyin > 0) {
      throw const ReturnRefused(ReturnRefusal.creditSale);
    }
    return _withReturned(receipt);
  }

  Future<ReturnableReceipt> _withReturned(ReceiptRow receipt) async {
    final items = await (_db.select(_db.receiptItemsTable)
          ..where((i) => i.tenantId.equals(_tenantId) & i.receiptId.equals(receipt.id)))
        .get();
    final returnIds = (await (_db.select(_db.receiptsTable)
              ..where((r) =>
                  r.tenantId.equals(_tenantId) &
                  r.isReturn.equals(true) &
                  r.refundForReceiptId.equals(receipt.id)))
            .get())
        .map((r) => r.id)
        .toList();
    final returnedItems = returnIds.isEmpty
        ? const <ReceiptItemRow>[]
        : await (_db.select(_db.receiptItemsTable)
              ..where((i) => i.tenantId.equals(_tenantId) & i.receiptId.isIn(returnIds)))
            .get();

    // Earlier returns are matched back to the sold lines product by product,
    // filling the first line of a product before the next.
    final unitsLeft = <String, int>{};
    final tiyinLeft = <String, int>{};
    for (final r in returnedItems) {
      final units = (r.weightGrams ?? 0) > 0 ? r.weightGrams! : r.quantity;
      unitsLeft[r.productId] = (unitsLeft[r.productId] ?? 0) + units;
      tiyinLeft[r.productId] = (tiyinLeft[r.productId] ?? 0) + r.itemTotalTiyin;
    }
    final lines = <ReturnableLine>[];
    for (final item in items) {
      final sold = (item.weightGrams ?? 0) > 0 ? item.weightGrams! : item.quantity;
      final units = (unitsLeft[item.productId] ?? 0).clamp(0, sold);
      final tiyin = (tiyinLeft[item.productId] ?? 0).clamp(0, item.itemTotalTiyin);
      unitsLeft[item.productId] = (unitsLeft[item.productId] ?? 0) - units;
      tiyinLeft[item.productId] = (tiyinLeft[item.productId] ?? 0) - tiyin;
      lines.add(ReturnableLine(item: item, returnedUnits: units, returnedTiyin: tiyin));
    }
    return ReturnableReceipt(receipt: receipt, lines: lines);
  }

  /// Make the return: [unitsByItemId] maps an original item id to the pieces
  /// (or, for weighted goods, grams) going back. Returns the new receipt id.
  Future<String> refund({
    required ReturnableReceipt original,
    required Map<String, int> unitsByItemId,
    required String shiftId,
    required String cashierId,
  }) async {
    // Re-read: another return may have been made since the screen loaded.
    final fresh = await _withReturned(original.receipt);
    final lines = <SalesLineInput>[];
    for (final l in fresh.lines) {
      final units = unitsByItemId[l.item.id] ?? 0;
      if (units <= 0) continue;
      if (units > l.remainingUnits || (l.isWeighted && units != l.remainingUnits)) {
        throw const ReturnRefused(ReturnRefusal.tooMuch);
      }
      lines.add(SalesLineInput(
        productId: l.item.productId,
        productName: l.item.productName,
        productBarcode: l.item.productBarcode,
        isWeighted: l.isWeighted,
        quantity: l.isWeighted ? 0 : units,
        weightGrams: l.isWeighted ? units : 0,
        unitPriceTiyin: l.item.unitPriceTiyin,
        itemTotalTiyin: l.lineTiyinFor(units),
        vatRate: l.item.vatRate,
        unit: l.isWeighted ? 'kg' : 'pcs',
      ));
    }
    if (lines.isEmpty) throw const ReturnRefused(ReturnRefusal.nothingPicked);

    final refund = fresh.refundTiyin(unitsByItemId);
    final shift = await _shifts.currentOpenById(shiftId);
    if (refund > ShiftRepository.expectedCashTiyin(shift)) {
      throw const ReturnRefused(ReturnRefusal.notEnoughCash);
    }
    final gross = lines.fold<int>(0, (s, l) => s + l.itemTotalTiyin);
    final vat = lines.fold<int>(0, (s, l) => s + Money.calculateVat(l.itemTotalTiyin, l.vatRate));

    final result = await _sales.completeSale(SalesCompletionInput(
      shiftId: shiftId,
      cashierId: cashierId,
      paymentType: 'cash',
      lines: lines,
      subtotalTiyin: gross,
      discountTiyin: gross - refund,
      totalTiyin: refund,
      vatAmountTiyin: gross == 0 ? 0 : vat * refund ~/ gross,
      cashAmountTiyin: refund,
      isReturn: true,
      refundForReceiptId: fresh.receipt.id,
    ));
    return result.receiptId;
  }
}
