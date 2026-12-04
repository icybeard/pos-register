import 'package:drift/drift.dart';

import '../../data/database.dart';
import '../../data/repositories/shift_repository.dart';

/// Opens, reads and closes the cashier's shift.
///
/// Shifts live in the register's own drift database and reach the central
/// server through `sync_outbox` (offline-first, like receipts). The central
/// API has no shift open/close routes, so screens must not call it for that.
///
/// Reads return the same snake_case shape as the server's
/// `GET /api/shifts/current/{cashierId}` (`shift_id`, `shift_number`,
/// `opened_at`, `*_tiyin` totals), so screens read one shape either way.
abstract interface class ShiftService {
  /// The open shift of [userId] on this register, or null.
  Future<Map<String, dynamic>?> current(String userId);

  /// The shift with [shiftId] if it is still open, or null.
  Future<Map<String, dynamic>?> byId(String shiftId);

  /// Opens a shift for [userId] and returns its id.
  Future<String> open(String userId, {int cashStartTiyin = 0});

  /// Closes [shiftId], recording the counted cash.
  Future<void> close(String shiftId, {int cashEndTiyin = 0});

  /// Puts cash into ([deposit] true) or takes it out of the drawer.
  Future<void> cashMove(String shiftId,
      {required int amountTiyin, required bool deposit});

  /// The shift's receipts, oldest first, in the server's snake_case shape
  /// (`id`, `receipt_number`, `total_amount_tiyin`, `cash_amount_tiyin`, …).
  Future<List<Map<String, dynamic>>> receipts(String shiftId);
}

class LocalShiftService implements ShiftService {
  LocalShiftService(
    this._db, {
    required String tenantId,
    required this.workstationId,
    this.storeId,
  })  : _tenantId = tenantId,
        _repo = ShiftRepository(_db, tenantId: tenantId);

  final AppDatabase _db;
  final String _tenantId;
  final ShiftRepository _repo;
  final String workstationId;
  final String? storeId;

  @override
  Future<Map<String, dynamic>?> current(String userId) async {
    final row =
        await _repo.currentOpen(workstationId: workstationId, userId: userId);
    return row == null ? null : toServerShape(row);
  }

  @override
  Future<Map<String, dynamic>?> byId(String shiftId) async {
    final q = _db.select(_db.shiftsTable)
      ..where((s) =>
          s.tenantId.equals(_tenantId) &
          s.id.equals(shiftId) &
          s.closedAt.isNull());
    final row = await q.getSingleOrNull();
    return row == null ? null : toServerShape(row);
  }

  @override
  Future<String> open(String userId, {int cashStartTiyin = 0}) async {
    final existing =
        await _repo.currentOpen(workstationId: workstationId, userId: userId);
    if (existing != null) return existing.id;
    return _repo.open(
      storeId: storeId,
      workstationId: workstationId,
      userId: userId,
      shiftNumber: await _nextShiftNumber(),
      cashStartTiyin: cashStartTiyin,
    );
  }

  @override
  Future<void> close(String shiftId, {int cashEndTiyin = 0}) =>
      _repo.close(shiftId, cashEndTiyin: cashEndTiyin);

  @override
  Future<void> cashMove(String shiftId,
          {required int amountTiyin, required bool deposit}) =>
      _repo.recordCashMove(shiftId, amountTiyin: amountTiyin, deposit: deposit);

  @override
  Future<List<Map<String, dynamic>>> receipts(String shiftId) async {
    final q = _db.select(_db.receiptsTable)
      ..where((r) => r.tenantId.equals(_tenantId) & r.shiftId.equals(shiftId))
      ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]);
    final rows = await q.get();
    return [for (final r in rows) receiptShape(r)];
  }

  /// Same keys as the receipt sync payload and the server's receipt rows.
  static Map<String, dynamic> receiptShape(ReceiptRow r) => {
        'id': r.id,
        'receipt_number': r.receiptNumber,
        'created_at': r.createdAt.toIso8601String(),
        'total_amount_tiyin': r.totalAmountTiyin,
        'vat_amount_tiyin': r.vatAmountTiyin,
        'discount_amount_tiyin': r.discountAmountTiyin,
        'cash_amount_tiyin': r.cashAmountTiyin,
        'card_amount_tiyin': r.cardAmountTiyin,
        'qr_amount_tiyin': r.qrAmountTiyin,
        'debt_amount_tiyin': r.debtAmountTiyin,
        'is_return': r.isReturn,
      };

  Future<int> _nextShiftNumber() async {
    final maxNumber = _db.shiftsTable.shiftNumber.max();
    final q = _db.selectOnly(_db.shiftsTable)
      ..addColumns([maxNumber])
      ..where(_db.shiftsTable.tenantId.equals(_tenantId) &
          _db.shiftsTable.workstationId.equals(workstationId));
    final row = await q.getSingle();
    return (row.read(maxNumber) ?? 0) + 1;
  }

  /// Same keys as the server's `CurrentShiftResponse`.
  static Map<String, dynamic> toServerShape(ShiftRow r) => {
        'shift_id': r.id,
        'shift_number': r.shiftNumber,
        'store_id': r.storeId,
        'workstation_id': r.workstationId,
        'user_id': r.userId,
        'opened_at': r.openedAt.toIso8601String(),
        'cash_start_tiyin': r.cashStartTiyin,
        'expected_cash_tiyin': ShiftRepository.expectedCashTiyin(r),
        'total_sales_tiyin': r.totalSalesTiyin,
        'total_cash_tiyin': r.totalCashTiyin,
        'total_card_tiyin': r.totalCardTiyin,
        'total_qr_tiyin': r.totalQrTiyin,
        'total_debt_tiyin': r.totalDebtTiyin,
        'total_returns_tiyin': r.totalReturnsTiyin,
        'total_deposits_tiyin': r.totalDepositsTiyin,
        'total_withdrawals_tiyin': r.totalWithdrawalsTiyin,
        'receipt_count': r.receiptCount,
        'return_count': r.returnCount,
      };
}

/// Used before the register is activated: there is no tenant or workstation
/// to open a shift on.
class DisabledShiftService implements ShiftService {
  const DisabledShiftService();

  static StateError _error() => StateError(
      'Shifts unavailable: register is not activated. Activate the device first.');

  @override
  Future<Map<String, dynamic>?> current(String userId) async => null;

  @override
  Future<Map<String, dynamic>?> byId(String shiftId) async => null;

  @override
  Future<String> open(String userId, {int cashStartTiyin = 0}) async =>
      throw _error();

  @override
  Future<void> close(String shiftId, {int cashEndTiyin = 0}) async =>
      throw _error();

  @override
  Future<void> cashMove(String shiftId,
          {required int amountTiyin, required bool deposit}) async =>
      throw _error();

  @override
  Future<List<Map<String, dynamic>>> receipts(String shiftId) async =>
      const [];
}
