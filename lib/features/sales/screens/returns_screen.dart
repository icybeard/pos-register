import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/hifi.dart';
import '../../../core/utils/money.dart';
import '../../../services/sales/return_service.dart';
import '../role_gate.dart';

/// Returns: find a sale this till made (by number or the id in its QR),
/// pick what comes back, hand the money back in cash.
///
/// The return is a new receipt written locally and synced like a sale (see
/// [ReturnService]); stock goes back on the shelf. A cashier needs a senior's
/// PIN, senior roles return on their own (see [approveIfNeeded]).
class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({
    super.key,
    required this.shiftId,
    required this.cashierId,
    required this.cashierName,
    required this.role,
  });

  final String? shiftId;
  final String cashierId;
  final String cashierName;
  final String role;

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  final _searchCtrl = TextEditingController();
  bool _busy = false;
  ReturnableReceipt? _receipt;
  String? _error;

  /// Item id → units going back (pieces, or grams for weighted goods).
  final Map<String, int> _picked = {};

  static const _muted = Color(0xFF645E52);

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  ReturnService? get _service => context.read<ReturnService?>();

  String _refusalText(AppLocalizations l, ReturnRefusal r) => switch (r) {
        ReturnRefusal.notFound => l.returnsNotFound,
        ReturnRefusal.creditSale => l.returnsCreditSale,
        ReturnRefusal.nothingPicked => l.returnsNothingPicked,
        ReturnRefusal.tooMuch => l.returnsTooMuch,
        ReturnRefusal.notEnoughCash => l.returnsNotEnoughCash,
      };

  Future<void> _lookup(String q) async {
    final l = AppLocalizations.of(context)!;
    final service = _service;
    if (q.trim().isEmpty || service == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final found = await service.find(q, currentShiftId: widget.shiftId);
      if (!mounted) return;
      setState(() {
        _receipt = found;
        _picked.clear();
        _error = found.hasAnythingLeft ? null : l.returnsNothingLeft;
      });
    } on ReturnRefused catch (e) {
      if (mounted) setState(() => _error = _refusalText(l, e.reason));
    } on Object catch (e) {
      debugPrint('[ReturnsScreen] lookup failed: $e');
      if (mounted) setState(() => _error = l.returnsFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  int get _refundTotal => _receipt?.refundTiyin(_picked) ?? 0;

  void _toggle(ReturnableLine line) {
    if (line.remainingUnits <= 0) return;
    setState(() {
      if (_picked.containsKey(line.item.id)) {
        _picked.remove(line.item.id);
      } else {
        _picked[line.item.id] = line.remainingUnits;
      }
    });
  }

  void _pickAll() {
    final r = _receipt;
    if (r == null) return;
    setState(() {
      for (final line in r.lines) {
        if (line.remainingUnits > 0) _picked[line.item.id] = line.remainingUnits;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Hifi.canvas,
      body: Column(children: [
        HifiChrome(
          leading: BackButton(color: Colors.white, onPressed: () => Navigator.of(context).maybePop()),
          shiftNumber: l.returnsTitle,
          cashierName: widget.cashierName,
        ),
        Expanded(
          child: Row(children: [
            Expanded(child: _leftPane(l)),
            _rightPanel(l),
          ]),
        ),
      ]),
    );
  }

  Widget _leftPane(AppLocalizations l) {
    final r = _receipt;
    return Container(
      color: Hifi.paneBg,
      padding: const EdgeInsets.all(10),
      child: Column(children: [
        HifiSearchField(
          controller: _searchCtrl,
          hint: l.returnsSearchHint,
          autofocus: true,
          onSubmitted: _lookup,
        ),
        const SizedBox(height: 8),
        if (_busy) const LinearProgressIndicator(minHeight: 2),
        if (widget.shiftId == null) _notice(l.posOpenShiftFirst),
        if (_error != null) _notice(_error!),
        if (r != null) ...[
          HifiSectionHeader(
            icon: '↩️',
            title: l.returnsReceiptHeader(r.receipt.receiptNumber, _time(r.receipt.createdAt)),
            trailing: Money.formatTenge(r.receipt.totalAmountTiyin),
          ),
          const SizedBox(height: 8),
          Expanded(child: _linesTable(l, r)),
          _totalsRow(l),
        ] else
          Expanded(child: _emptyState(l)),
      ]),
    );
  }

  Widget _notice(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text, style: Hifi.ui(size: 13, color: Hifi.danger)),
      );

  Widget _emptyState(AppLocalizations l) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.receipt_long_outlined, size: 64, color: Hifi.border),
          const SizedBox(height: 12),
          Text(l.returnsEmptyTitle, style: Hifi.ui(size: 14, color: _muted)),
          const SizedBox(height: 4),
          Text(l.returnsEmptyHint, style: Hifi.ui(size: 12, color: _muted)),
        ]),
      );

  static String _time(DateTime utc) {
    final d = utc.toLocal();
    String p(int n) => n.toString().padLeft(2, '0');
    return '${p(d.day)}.${p(d.month)} ${p(d.hour)}:${p(d.minute)}';
  }

  Widget _linesTable(AppLocalizations l, ReturnableReceipt r) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Hifi.border), borderRadius: BorderRadius.circular(4)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Column(children: [
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              color: Hifi.tableHead,
              border: Border(bottom: BorderSide(color: Hifi.border)),
            ),
            child: Row(children: [
              const SizedBox(width: 44),
              Expanded(child: _th(l.returnsColName)),
              SizedBox(width: 120, child: _th(l.returnsColQty, align: TextAlign.center)),
              SizedBox(width: 120, child: _th(l.returnsColSum, align: TextAlign.right)),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [for (final line in r.lines) _line(l, line)],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _line(AppLocalizations l, ReturnableLine line) {
    final units = _picked[line.item.id];
    final on = units != null;
    final left = line.remainingUnits;
    final unit = line.isWeighted ? 'г' : l.returnsPieces;
    final sub = line.returnedUnits > 0
        ? l.returnsBoughtAndReturned('${line.soldUnits} $unit', '${line.returnedUnits} $unit')
        : l.returnsBought('${line.soldUnits} $unit');
    return InkWell(
      onTap: left > 0 ? () => _toggle(line) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: on ? const Color(0xFFFEF6E0) : Colors.white,
          border: const Border(bottom: BorderSide(color: Hifi.divider)),
        ),
        child: Row(children: [
          SizedBox(width: 44, child: _checkbox(on, enabled: left > 0)),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(line.item.productName, style: Hifi.ui(size: 13, color: left > 0 ? null : _muted)),
              Text(sub, style: Hifi.ui(size: 11, color: _muted)),
            ]),
          ),
          SizedBox(
            width: 120,
            child: Center(
              child: line.isWeighted || !on
                  ? Text(on ? '$units $unit' : '—', style: Hifi.mono(size: 13, color: _muted))
                  : HifiStepper(
                      value: units,
                      buttonSize: 26,
                      onDec: units > 1 ? () => setState(() => _picked[line.item.id] = units - 1) : null,
                      onInc: units < left ? () => setState(() => _picked[line.item.id] = units + 1) : null,
                    ),
            ),
          ),
          SizedBox(
            width: 120,
            child: Text(
              Money.formatTenge(on ? line.lineTiyinFor(units) : line.item.itemTotalTiyin),
              textAlign: TextAlign.right,
              style: Hifi.mono(size: 13, weight: FontWeight.w600, color: on ? null : _muted),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _checkbox(bool on, {required bool enabled}) => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: on ? Hifi.chrome : Colors.white,
          border: Border.all(color: on ? Hifi.chrome : (enabled ? Hifi.border : Hifi.divider), width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: on ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
      );

  Widget _totalsRow(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(l.returnsPositions(_picked.length), style: Hifi.ui(size: 13, color: _muted)),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text('${l.returnsTotal}: ', style: Hifi.ui(size: 20, weight: FontWeight.w700, color: Hifi.danger)),
          Text('−${Money.formatTenge(_refundTotal)}', style: Hifi.mono(size: 26, weight: FontWeight.w700, color: Hifi.danger)),
        ]),
      ]),
    );
  }

  Widget _th(String label, {TextAlign align = TextAlign.left}) => Text(
        label.toUpperCase(),
        textAlign: align,
        style: Hifi.ui(size: 11, weight: FontWeight.w600, color: _muted).copyWith(letterSpacing: 0.3),
      );

  Widget _rightPanel(AppLocalizations l) {
    final r = _receipt;
    final canRefund = _refundTotal > 0 && widget.shiftId != null && !_busy;
    return ActionGridPanel(
      tiles: [
        ActionTile(label: l.returnsSelectAll, hotkey: 'F3', onTap: r == null ? null : _pickAll),
        ActionTile(label: l.returnsClearAll, onTap: _picked.isEmpty ? null : () => setState(_picked.clear)),
        ActionTile(
          label: l.returnsNewSearch,
          onTap: () => setState(() {
            _searchCtrl.clear();
            _receipt = null;
            _picked.clear();
            _error = null;
          }),
        ),
      ],
      voidTile: ActionTile(
        label: l.cancel,
        variant: HifiTileVariant.red,
        hotkey: 'Esc',
        onTap: () => Navigator.of(context).maybePop(),
      ),
      payTile: ActionTile(
        label: canRefund ? '↩ ${l.returnsAction} · ${Money.formatTenge(_refundTotal)}' : '↩ ${l.returnsAction}',
        hotkey: 'F2',
        variant: HifiTileVariant.pay,
        fontSize: 18,
        onTap: canRefund ? _confirm : null,
      ),
    );
  }

  Future<void> _confirm() async {
    final l = AppLocalizations.of(context)!;
    final service = _service;
    final original = _receipt;
    if (service == null || original == null || widget.shiftId == null) return;
    final amount = Money.formatTenge(_refundTotal);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(l.returnsConfirmTitle, style: Hifi.ui(size: 16, weight: FontWeight.w700, color: Hifi.chrome)),
        content: Text(l.returnsConfirmBody(amount), style: Hifi.ui(size: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Hifi.danger),
            child: Text(l.returnsConfirmTitle),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final approved = await approveIfNeeded(context, role: widget.role, reason: l.returnsApprovalReason(amount));
    if (!approved || !mounted) return;

    setState(() => _busy = true);
    try {
      await service.refund(
        original: original,
        unitsByItemId: Map.of(_picked),
        shiftId: widget.shiftId!,
        cashierId: widget.cashierId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l.returnsDone(amount)),
        backgroundColor: PosColors.of(context).successFg,
      ));
      Navigator.of(context).pop();
    } on ReturnRefused catch (e) {
      if (mounted) setState(() => _error = _refusalText(l, e.reason));
    } on Object catch (e) {
      debugPrint('[ReturnsScreen] refund failed: $e');
      if (mounted) setState(() => _error = l.returnsFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
