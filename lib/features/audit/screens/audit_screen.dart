import 'dart:convert';

import 'package:flutter/material.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/api_client.dart';

class AuditScreen extends StatefulWidget {
  final ApiClient api;
  const AuditScreen({super.key, required this.api});

  @override
  State<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends State<AuditScreen> {
  List<Map<String, dynamic>> _entries = [];
  Map<String, String> _names = const {};
  int _total = 0;
  bool _loading = true;
  bool _failed = false;
  static const _take = 50;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// `GET /api/audit` (owner/admin). Rows carry `user_id` only, so names
  /// come from the staff list, fetched once.
  Future<void> _load({bool reset = true}) async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      if (_names.isEmpty) _names = await _staffNames();
      final resp = await widget.api.listAudit(skip: reset ? 0 : _entries.length, take: _take);
      final page = (resp['entries'] as List? ?? const []).cast<Map<String, dynamic>>();
      if (!mounted) return;
      setState(() {
        _entries = reset ? page : [..._entries, ...page];
        _total = (resp['total'] as num?)?.toInt() ?? 0;
        _loading = false;
      });
    } on Exception catch (e) {
      debugPrint('AuditScreen load failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<Map<String, String>> _staffNames() async {
    try {
      final resp = await widget.api.listCashiers();
      return {
        for (final c in (resp['cashiers'] as List? ?? const []).cast<Map<String, dynamic>>())
          if (c['id'] is String) c['id'] as String: (c['name'] as String?) ?? '',
      };
    } on Exception catch (e) {
      debugPrint('AuditScreen staff names failed: $e');
      return const {};
    }
  }

  Future<void> _loadMore() => _load(reset: false);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _load(),
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.auditTitle,
                  style: const TextStyle(fontFamily: 'Inter', fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                const SizedBox(height: 4),
                Text(l.auditTotalLabel(_total),
                  style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: cs.onSurfaceVariant)),
              ])),
              IconButton(onPressed: () => _load(), icon: const Icon(Icons.refresh_rounded)),
            ]),
          )),

          if (_loading && _entries.isEmpty)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)))
          else if (_failed && _entries.isEmpty)
            SliverFillRemaining(
              child: Center(child: Text(l.auditLoadFailed, textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Inter', color: cs.onSurfaceVariant))),
            )
          else if (_entries.isEmpty)
            SliverFillRemaining(
              child: Center(child: Text(l.auditEmpty, style: TextStyle(fontFamily: 'Inter', color: cs.outline))),
            )
          else ...[
            SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) => _AuditRow(entry: _entries[i], names: _names),
              childCount: _entries.length,
            )),
            if (_entries.length < _total)
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(child: TextButton(
                  onPressed: _loadMore,
                  child: Text(l.loadMore, style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600)),
                )),
              )),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ]),
      ),
    );
  }
}

class _AuditRow extends StatelessWidget {
  final Map<String, dynamic> entry;
  final Map<String, String> names;
  const _AuditRow({required this.entry, required this.names});

  String get _action => entry['action'] as String? ?? '';
  String get _entity => entry['entity_type'] as String? ?? '';

  String _who(AppLocalizations l) {
    final id = entry['user_id'] as String?;
    if (id == null) return l.auditSystem;
    final name = names[id];
    return name == null || name.isEmpty ? id.substring(0, 8) : name;
  }

  void _showDetailDialog(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final before = _pretty(entry['before_json']);
    final after = _pretty(entry['after_json']);
    Widget json(String label, String text) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 12),
          Text(label, style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: cs.outline)),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(10)),
            child: SelectableText(text, style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12)),
          ),
        ]);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: _actionColor(context).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_actionIcon(), size: 18, color: _actionColor(context)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(_title(l), style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, fontSize: 16))),
        ]),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              _DetailLine(l.auditWhen, _formatDate(entry['created_at'] as String? ?? '').replaceAll('\n', ' ')),
              const SizedBox(height: 8),
              _DetailLine(l.auditWho, _who(l)),
              const SizedBox(height: 8),
              _DetailLine(l.auditObject, '${_entityLabel(l)} (${entry['entity_id'] ?? '—'})'),
              if (before != null) json(l.auditBefore, before),
              if (after != null) json(l.auditAfter, after),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close)),
        ],
      ),
    );
  }

  static String? _pretty(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(raw));
    } on FormatException {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          onTap: () => _showDetailDialog(context),
          leading: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: _actionColor(context).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_actionIcon(), size: 18, color: _actionColor(context)),
          ),
          title: Text(
            _title(l),
            style: const TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(_who(l), style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: cs.onSurfaceVariant)),
          trailing: Text(
            _formatDate(entry['created_at'] as String? ?? ''),
            style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: cs.outline),
          ),
        ),
      ),
    );
  }

  /// «Товар · Изменение»: the server logs insert/update/delete per entity.
  String _title(AppLocalizations l) {
    final op = switch (_action) {
      'insert' => l.auditOpInsert,
      'update' => l.auditOpUpdate,
      'delete' => l.auditOpDelete,
      _ => _action,
    };
    return '${_entityLabel(l)} · $op';
  }

  String _entityLabel(AppLocalizations l) => switch (_entity) {
        'Product' => l.auditEntityProduct,
        'Receipt' => l.auditEntityReceipt,
        'Shift' => l.auditEntityShift,
        'Debt' => l.auditEntityDebt,
        'DebtPayment' => l.auditEntityDebtPayment,
        'Client' => l.auditEntityClient,
        'User' => l.auditEntityUser,
        'Category' => l.auditEntityCategory,
        'GoodsReceipt' => l.auditEntityGoodsReceipt,
        'Supplier' => l.auditEntitySupplier,
        'StockMovement' => l.auditEntityStockMovement,
        _ => _entity,
      };

  Color _actionColor(BuildContext context) {
    final pos = PosColors.of(context);
    return switch (_action) {
      'insert' => pos.successFg,
      'delete' => pos.errorFg,
      _ => pos.accentFg,
    };
  }

  IconData _actionIcon() => switch (_entity) {
        'Receipt' => Icons.receipt_rounded,
        'Shift' => Icons.lock_clock_rounded,
        'Product' => _action == 'delete' ? Icons.delete_rounded : Icons.inventory_2_rounded,
        'Debt' || 'DebtPayment' => Icons.payments_rounded,
        'User' => Icons.person_rounded,
        'GoodsReceipt' => Icons.local_shipping_rounded,
        _ => Icons.info_outline_rounded,
      };

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso;
    String p(int n) => n.toString().padLeft(2, '0');
    return '${p(dt.day)}.${p(dt.month)} ${dt.year}\n${p(dt.hour)}:${p(dt.minute)}';
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  const _DetailLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      SizedBox(width: 80, child: Text(label, style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: cs.outline))),
      Expanded(child: Text(value, style: const TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600))),
    ]);
  }
}
