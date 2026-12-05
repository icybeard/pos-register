import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/hifi.dart';
import '../../../core/utils/money.dart';
import '../../../services/api_client.dart';
import '../../../services/sales/shift_service.dart';
import '../debts_ledger.dart';

/// «Долги»: who owes the shop, and taking a payment against it.
///
/// Debts come from `GET /api/debts`; a credit sale on any till creates one.
/// A payment goes to the client's oldest debts first (`POST /api/debts/{id}/pay`)
/// and the cash is then put into this till's drawer as a deposit, so the
/// shift's expected cash matches what is counted at close.
class DebtsScreen extends StatefulWidget {
  final ApiClient api;
  final String cashierId;

  /// The open shift, when the caller knows it (the sale screen does). When
  /// null, the cashier's open shift is looked up at payment time.
  final String? shiftId;

  const DebtsScreen({super.key, required this.api, required this.cashierId, this.shiftId});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  static const _overdueDays = 14;
  static const _muted = Color(0xFF56626E);

  bool _loading = true;
  bool _paying = false;
  bool _loadFailed = false;
  bool _overdueOnly = false;
  List<Debtor> _debtors = const [];
  String? _selectedId;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final resp = await widget.api.listDebts(status: 'open');
      final rows = (resp['debts'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
      final debtors = groupDebtors(rows);
      if (!mounted) return;
      setState(() {
        _debtors = debtors;
        if (!debtors.any((d) => d.clientId == _selectedId)) {
          _selectedId = debtors.isEmpty ? null : debtors.first.clientId;
        }
        _loading = false;
      });
    } on Exception catch (e) {
      debugPrint('DebtsScreen load failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Debtor? get _selected {
    for (final d in _debtors) {
      if (d.clientId == _selectedId) return d;
    }
    return null;
  }

  List<Debtor> get _visible {
    final now = DateTime.now();
    final q = _search.toLowerCase();
    return _debtors
        .where((d) => !_overdueOnly || d.daysOverdue(now) > _overdueDays)
        .where((d) => q.isEmpty || d.name.toLowerCase().contains(q) || d.phone.contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    // Pushed from the sale screen it needs its own bar with a back button;
    // as a shell page the shell already draws one.
    final pushed = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: Hifi.canvas,
      body: Column(children: [
        if (pushed)
          HifiChrome(
            leading: BackButton(color: Colors.white, onPressed: () => Navigator.of(context).maybePop()),
            shiftNumber: l.debtsTitle,
          ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _loadFailed
                  ? _errorState(l)
                  : LayoutBuilder(builder: (context, c) {
                      if (c.maxWidth < 700) return _narrowBody(l);
                      return Row(children: [Expanded(child: _wideBody(l)), _rightPanel(l, pushed)]);
                    }),
        ),
      ]),
    );
  }

  Widget _errorState(AppLocalizations l) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_rounded, size: 40, color: _muted),
            const SizedBox(height: 12),
            Text(l.debtsLoadFailed,
                textAlign: TextAlign.center,
                style: Hifi.ui(size: 15, weight: FontWeight.w500, color: const Color(0xFF141A20))),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Hifi.chrome),
              onPressed: _load,
              child: Text(l.debtsRetry),
            ),
          ]),
        ),
      );

  /// Phone: list on top, the selected client below, then the pay button.
  Widget _narrowBody(AppLocalizations l) {
    final d = _selected;
    return Container(
      color: Hifi.paneBg,
      padding: const EdgeInsets.all(10),
      child: Column(children: [
        Expanded(child: _list(l)),
        if (d != null) ...[
          const SizedBox(height: 8),
          SizedBox(height: 220, child: _detail(l)),
        ],
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Hifi.chrome,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: d == null || _paying ? null : () => _payDown(d),
            child: Text(
              _payLabel(l, d),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Hifi.ui(size: 14, weight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ),
      ]),
    );
  }

  String _payLabel(AppLocalizations l, Debtor? d) =>
      d == null ? l.debtsPayButton : l.debtsPayFor(d.shortName, Money.formatTenge(d.balanceTiyin));

  Widget _wideBody(AppLocalizations l) => Container(
        color: Hifi.paneBg,
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          SizedBox(width: 320, child: _list(l)),
          const SizedBox(width: 8),
          Expanded(child: _detail(l)),
        ]),
      );

  Widget _list(AppLocalizations l) {
    final visible = _visible;
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Hifi.border), borderRadius: BorderRadius.circular(4)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(6),
            child: HifiSearchField(hint: l.debtsSearchHint, onChanged: (v) => setState(() => _search = v)),
          ),
          Expanded(
            child: visible.isEmpty
                ? Center(child: Text(l.debtsNone, style: Hifi.ui(size: 13, color: _muted)))
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: visible.length,
                    itemBuilder: (context, i) => _debtorRow(l, visible[i]),
                  ),
          ),
        ]),
      ),
    );
  }

  Color _ageColor(int days) => days > _overdueDays ? Hifi.danger : days > 7 ? Hifi.warn : Hifi.chrome;

  Widget _debtorRow(AppLocalizations l, Debtor d) {
    final selected = _selectedId == d.clientId;
    final days = d.daysOverdue(DateTime.now());
    return Material(
      color: selected ? const Color(0xFFF7F9FA) : Colors.white,
      child: InkWell(
        onTap: () => setState(() => _selectedId = d.clientId),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: const BorderSide(color: Hifi.divider),
              left: BorderSide(color: selected ? Hifi.chrome : Colors.transparent, width: 3),
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(d.name, style: Hifi.ui(size: 13, weight: FontWeight.w600))),
              Text(Money.formatTenge(d.balanceTiyin),
                  style: Hifi.mono(size: 13, weight: FontWeight.w700, color: _ageColor(days))),
            ]),
            const SizedBox(height: 2),
            Row(children: [
              Expanded(child: Text(d.phone, style: Hifi.ui(size: 11, color: _muted))),
              Text(days == 0 ? l.debtsToday : l.debtsDaysAgo(days), style: Hifi.ui(size: 11, color: _muted)),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _detail(AppLocalizations l) {
    final d = _selected;
    if (d == null) {
      return Center(child: Text(l.debtsPickClient, style: Hifi.ui(size: 13, color: _muted)));
    }
    final last = d.lastActivity == null ? '—' : _date(d.lastActivity!);
    return Column(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Hifi.infoStrip,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Hifi.border),
        ),
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: Hifi.chrome, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              d.name.characters.first,
              style: Hifi.ui(size: 16, weight: FontWeight.w700, color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(d.name, style: Hifi.ui(size: 15, weight: FontWeight.w700, color: Hifi.chrome)),
              Text(l.debtsLastOp(d.phone, last), style: Hifi.ui(size: 11, color: _muted)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(l.debtsBalance, style: Hifi.ui(size: 10, color: _muted)),
            Text(Money.formatTenge(d.balanceTiyin),
                style: Hifi.mono(
                    size: 22, weight: FontWeight.w700, color: _ageColor(d.daysOverdue(DateTime.now())))),
          ]),
        ]),
      ),
      const SizedBox(height: 8),
      Expanded(child: _history(l, d)),
    ]);
  }

  String _date(DateTime d) {
    String p(int n) => n.toString().padLeft(2, '0');
    return '${p(d.day)}.${p(d.month)}.${d.year}';
  }

  Widget _history(AppLocalizations l, Debtor d) {
    final box = BoxDecoration(border: Border.all(color: Hifi.border), borderRadius: BorderRadius.circular(4));
    if (d.history.isEmpty) {
      return Container(
        decoration: box,
        child: Center(child: Text(l.debtsNoHistory, style: Hifi.ui(size: 13, color: _muted))),
      );
    }
    return Container(
      decoration: box,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Column(children: [
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(color: Hifi.tableHead, border: Border(bottom: BorderSide(color: Hifi.border))),
            child: Row(children: [
              SizedBox(width: 90, child: _th(l.debtsColDate)),
              Expanded(child: _th(l.debtsColOp)),
              SizedBox(width: 110, child: _th(l.debtsColSum, align: TextAlign.right)),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: d.history.length,
              itemBuilder: (context, i) => _historyRow(l, d.history[i]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _historyRow(AppLocalizations l, DebtEntry e) {
    final color = e.isPayment ? Hifi.success : Hifi.danger;
    final amount = e.isPayment
        ? '−${Money.formatTenge(e.amountTiyin.abs())}'
        : '+${Money.formatTenge(e.amountTiyin)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Hifi.divider))),
      child: Row(children: [
        SizedBox(width: 90, child: Text(_date(e.when), style: Hifi.mono(size: 12, color: _muted))),
        Expanded(
          child: Text(e.isPayment ? l.debtsEntryPayment : l.debtsEntrySale,
              style: Hifi.ui(size: 12, weight: FontWeight.w600, color: color)),
        ),
        SizedBox(
          width: 110,
          child: Text(amount,
              textAlign: TextAlign.right, style: Hifi.mono(size: 12, weight: FontWeight.w600, color: color)),
        ),
      ]),
    );
  }

  Widget _th(String label, {TextAlign align = TextAlign.left}) => Text(
        label,
        textAlign: align,
        style: Hifi.ui(size: 11, weight: FontWeight.w600, color: const Color(0xFF4E5A66)).copyWith(letterSpacing: 0.3),
      );

  Widget _rightPanel(AppLocalizations l, bool pushed) {
    final d = _selected;
    return ActionGridPanel(
      tiles: [
        ActionTile(label: l.debtsRefresh, hotkey: 'F5', onTap: _loading ? null : _load),
        ActionTile(
          label: _overdueOnly ? l.debtsShowAll : l.debtsOverdueOnly,
          hotkey: 'F6',
          onTap: () => setState(() => _overdueOnly = !_overdueOnly),
        ),
      ],
      // As a shell page there is nothing to close, and Esc stays the
      // shell's «сменить кассира».
      voidTile: pushed
          ? ActionTile(
              label: l.debtsClose,
              variant: HifiTileVariant.red,
              hotkey: 'Esc',
              onTap: () => Navigator.of(context).maybePop(),
            )
          : null,
      payTile: ActionTile(
        label: _payLabel(l, d),
        variant: HifiTileVariant.pay,
        hotkey: 'F2',
        fontSize: 16,
        onTap: d == null || _paying ? null : () => _payDown(d),
      ),
    );
  }

  Future<String?> _openShiftId() async {
    if (widget.shiftId != null) return widget.shiftId;
    final current = await context.read<ShiftService>().current(widget.cashierId);
    return current?['shift_id'] as String?;
  }

  Future<void> _payDown(Debtor d) async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final shifts = context.read<ShiftService>();
    // The cash goes into this till's drawer, so a shift must be open.
    final shiftId = await _openShiftId();
    if (!mounted) return;
    if (shiftId == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.posOpenShiftFirst)));
      return;
    }
    final amount = await _askAmount(l, d);
    if (amount == null || !mounted) return;

    setState(() => _paying = true);
    final paid = await _sendPayments(d, amount, shiftId);
    final String message;
    if (paid == 0) {
      message = l.debtsPayFailed;
    } else if (!await _depositToDrawer(shifts, shiftId, paid)) {
      message = l.debtsDrawerFailed(Money.formatTenge(paid));
    } else if (paid < amount) {
      message = l.debtsPayPartial(Money.formatTenge(paid));
    } else {
      message = l.debtsPaidFrom(Money.formatTenge(paid), d.name);
    }
    if (!mounted) return;
    setState(() => _paying = false);
    messenger.showSnackBar(SnackBar(content: Text(message)));
    unawaited(_load());
  }

  /// Pays the client's debts oldest first. Returns how much went through;
  /// stops at the first failure so nothing is paid twice on a retry.
  Future<int> _sendPayments(Debtor d, int amount, String shiftId) async {
    var paid = 0;
    for (final (debtId, part) in allocatePayment(d.openDebts, amount)) {
      try {
        await widget.api.payDebt(debtId, {'amount_tiyin': part, 'shift_id': shiftId});
        paid += part;
      } on Exception catch (e) {
        debugPrint('DebtsScreen pay $debtId failed: $e');
        break;
      }
    }
    return paid;
  }

  Future<bool> _depositToDrawer(ShiftService shifts, String shiftId, int amount) async {
    try {
      await shifts.cashMove(shiftId, amountTiyin: amount, deposit: true);
      return true;
    } on Exception catch (e) {
      debugPrint('DebtsScreen drawer deposit failed: $e');
      return false;
    }
  }

  Future<int?> _askAmount(AppLocalizations l, Debtor d) {
    final ctrl = TextEditingController(text: (d.balanceTiyin ~/ 100).toString());
    String? error;
    return showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) {
        void submit() {
          final tiyin = ((double.tryParse(ctrl.text.replaceAll(',', '.').replaceAll(' ', '')) ?? 0) * 100).round();
          if (tiyin <= 0) {
            setLocal(() => error = l.debtsEnterAmount);
          } else if (tiyin > d.balanceTiyin) {
            setLocal(() => error = l.debtsPayTooMuch(Money.formatTenge(d.balanceTiyin)));
          } else {
            Navigator.pop(ctx, tiyin);
          }
        }

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text('${l.debtsPayTitle} · ${d.name}',
              style: Hifi.ui(size: 16, weight: FontWeight.w700, color: Hifi.chrome)),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(suffixText: '₸', errorText: error),
            onSubmitted: (_) => submit(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(onPressed: submit, child: Text(l.debtsPayAccept)),
          ],
        );
      }),
    );
  }
}
