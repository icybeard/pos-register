import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/hifi.dart';
import '../../../core/utils/friendly_error.dart';
import '../../../core/utils/money.dart';
import '../../../services/sales/shift_service.dart';

/// X-report bottom sheet — non-destructive shift snapshot. Aggregates the
/// shift's receipts from the register's own database ([ShiftService.receipts],
/// so it works offline) and shows totals by tender, discount, returns, and
/// receipt count, plus the shift's cash moves and the cash expected in the
/// drawer ([ShiftService.byId]) while the shift is open. Printing the sheet is left to the OS share flow (out of
/// scope here); the numbers on screen match what the fiscal X-report would
/// emit.
class XReportSheet extends StatelessWidget {
  final ShiftService shifts;
  final String shiftId;
  final String cashierName;
  const XReportSheet({super.key, required this.shifts, required this.shiftId, required this.cashierName});

  static Future<void> show(BuildContext context, {required String shiftId, required String cashierName}) {
    final shifts = context.read<ShiftService>();
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: XReportSheet(shifts: shifts, shiftId: shiftId, cashierName: cashierName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(List<Map<String, dynamic>>, Map<String, dynamic>?)>(
      future: _load(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(friendlyError(AppLocalizations.of(context)!, snap.error!), style: Hifi.ui(size: 13, color: Hifi.danger))),
          );
        }
        final (receipts, shift) = snap.data!;
        return _Body(receipts: receipts, shift: shift, shiftId: shiftId, cashierName: cashierName);
      },
    );
  }

  Future<(List<Map<String, dynamic>>, Map<String, dynamic>?)> _load() async {
    final receipts = await shifts.receipts(shiftId);
    final shift = await shifts.byId(shiftId);
    return (receipts, shift);
  }
}

class _Body extends StatelessWidget {
  final List<Map<String, dynamic>> receipts;

  /// The open shift in [ShiftService] shape, or null once it is closed.
  final Map<String, dynamic>? shift;
  final String shiftId;
  final String cashierName;
  const _Body({required this.receipts, required this.shift, required this.shiftId, required this.cashierName});

  @override
  Widget build(BuildContext context) {
    var cash = 0, card = 0, qr = 0, discount = 0, returnsTotal = 0, turnover = 0;
    var returnsCount = 0;
    for (final r in receipts) {
      final total = _int(r, 'total_amount_tiyin');
      final cashAmt = _int(r, 'cash_amount_tiyin');
      final cardAmt = _int(r, 'card_amount_tiyin');
      final qrAmt = _int(r, 'qr_amount_tiyin');
      final disc = _int(r, 'discount_amount_tiyin');
      if (r['is_return'] == true) {
        returnsTotal += total;
        returnsCount++;
      } else {
        turnover += total;
        cash += cashAmt;
        card += cardAmt;
        qr += qrAmt;
        discount += disc;
      }
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.receipt_long, color: Hifi.chrome),
          const SizedBox(width: 8),
          Text('X-отчёт · текущий срез смены',
              style: Hifi.ui(size: 16, weight: FontWeight.w700, color: Hifi.chrome)),
          const Spacer(),
          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
        ]),
        const SizedBox(height: 4),
        Text('Кассир: $cashierName · смена не закрывается',
            style: Hifi.ui(size: 12, color: const Color(0xFF56626E))),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.6,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _kpi('ЧЕКОВ', '${receipts.length - returnsCount}', Hifi.chrome),
            _kpi('ВОЗВРАТОВ', '$returnsCount', Hifi.danger),
            _kpi('ОБОРОТ', Money.formatTenge(turnover), Hifi.chrome),
            _kpi('НАЛИЧНЫЕ', Money.formatTenge(cash), Hifi.success),
            _kpi('КАРТА', Money.formatTenge(card), Hifi.success),
            _kpi('QR / KASPI', Money.formatTenge(qr), Hifi.success),
            _kpi('СКИДКИ', _minus(discount), Hifi.warn),
            _kpi('ВОЗВРАТЫ', _minus(returnsTotal), Hifi.danger),
            _kpi('НЕТТО', Money.formatTenge(turnover - returnsTotal), Hifi.chrome),
            if (shift case final s?) ...[
              _kpi('ВНЕСЕНИЯ', Money.formatTenge(_int(s, 'total_deposits_tiyin')), Hifi.success),
              _kpi('ИЗЪЯТИЯ', _minus(_int(s, 'total_withdrawals_tiyin')), Hifi.danger),
              _kpi('В КАССЕ', Money.formatTenge(_int(s, 'expected_cash_tiyin')), Hifi.chrome),
            ],
          ],
        ),
        const SizedBox(height: 16),
        Expanded(child: _list(receipts)),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Закрыть')),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Печать X-отчёта — требуется драйвер чекового принтера')),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Hifi.chrome),
            icon: const Icon(Icons.print),
            label: const Text('Печать'),
          ),
        ]),
      ]),
    );
  }

  static int _int(Map<String, dynamic> r, String key) => (r[key] as num?)?.toInt() ?? 0;

  /// An amount taken off, with a minus sign unless it is zero.
  static String _minus(int tiyin) =>
      tiyin == 0 ? Money.formatTenge(0) : '−${Money.formatTenge(tiyin.abs())}';

  /// Tender label from the amounts paid; "Смешанная" when more than one.
  static String _tender(Map<String, dynamic> r) {
    final paid = <String>[
      if (_int(r, 'cash_amount_tiyin') > 0) 'Наличные',
      if (_int(r, 'card_amount_tiyin') > 0) 'Карта',
      if (_int(r, 'qr_amount_tiyin') > 0) 'QR',
      if (_int(r, 'debt_amount_tiyin') > 0) 'Долг',
    ];
    if (paid.isEmpty) return '—';
    return paid.length == 1 ? paid.single : 'Смешанная';
  }

  Widget _kpi(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Hifi.tableHead,
        border: Border.all(color: Hifi.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(label, style: Hifi.ui(size: 10, color: const Color(0xFF56626E)).copyWith(letterSpacing: 0.5)),
        const SizedBox(height: 2),
        Text(value, style: Hifi.mono(size: 14, weight: FontWeight.w700, color: color), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    );
  }

  Widget _list(List<Map<String, dynamic>> receipts) {
    if (receipts.isEmpty) {
      return Center(child: Text('Операций за смену ещё нет', style: Hifi.ui(size: 13, color: const Color(0xFF5E6A76))));
    }
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Hifi.border), borderRadius: BorderRadius.circular(4)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: ListView.builder(
          itemCount: receipts.length,
          itemBuilder: (context, i) {
            final r = receipts[i];
            final total = _int(r, 'total_amount_tiyin');
            final no = (r['receipt_number'] ?? r['id'] ?? '—').toString();
            final tender = _tender(r);
            final isRefund = r['is_return'] == true;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Hifi.divider))),
              child: Row(children: [
                Expanded(child: Text('№$no · ${isRefund ? "Возврат" : "Продажа"}', style: Hifi.ui(size: 12))),
                SizedBox(width: 100, child: Text(tender, style: Hifi.ui(size: 12, color: const Color(0xFF56626E)))),
                SizedBox(
                  width: 120,
                  child: Text(
                    isRefund ? '−${Money.formatTenge(total.abs())}' : Money.formatTenge(total),
                    textAlign: TextAlign.right,
                    style: Hifi.mono(size: 12, weight: FontWeight.w600, color: isRefund ? Hifi.danger : Hifi.chrome),
                  ),
                ),
              ]),
            );
          },
        ),
      ),
    );
  }
}
