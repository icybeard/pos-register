/// Pure logic behind «Долги»: turns `GET /api/debts` rows into one line per
/// client, and splits a payment across that client's open debts.
///
/// Kept apart from the screen so it can be tested without widgets.
library;

/// One event in a client's history: a credit sale (+) or a payment (−).
class DebtEntry {
  const DebtEntry({required this.when, required this.isPayment, required this.amountTiyin});

  final DateTime when;
  final bool isPayment;

  /// Positive for a sale on credit, negative for a payment.
  final int amountTiyin;
}

/// An open debt the client still owes on, as the pay call needs it.
class OpenDebt {
  const OpenDebt({required this.id, required this.balanceTiyin, required this.createdAt});

  final String id;
  final int balanceTiyin;
  final DateTime createdAt;
}

/// Everything the screen shows for one client.
class Debtor {
  const Debtor({
    required this.clientId,
    required this.name,
    required this.phone,
    required this.balanceTiyin,
    required this.lastActivity,
    required this.oldestOpen,
    required this.openDebts,
    required this.history,
  });

  final String clientId;
  final String name;
  final String phone;
  final int balanceTiyin;
  final DateTime? lastActivity;

  /// When the oldest unpaid debt was taken; drives the overdue colour.
  final DateTime? oldestOpen;

  /// Oldest first: payments go to these in order.
  final List<OpenDebt> openDebts;

  /// Newest first.
  final List<DebtEntry> history;

  String get shortName {
    final first = name.trim().split(RegExp(r'\s+')).first;
    return first.isEmpty ? name : first;
  }

  int daysOverdue(DateTime now) => oldestOpen == null ? 0 : now.difference(oldestOpen!).inDays;
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
int _int(Object? v) => v is num ? v.toInt() : 0;

/// Groups `debts` rows (snake_case, as the server sends them) by client.
/// Only clients who still owe something are returned, largest debt first.
List<Debtor> groupDebtors(List<Map<String, dynamic>> rows) {
  final byClient = <String, List<Map<String, dynamic>>>{};
  for (final r in rows) {
    final id = r['client_id'] as String?;
    if (id == null || id.isEmpty) continue;
    byClient.putIfAbsent(id, () => []).add(r);
  }

  final debtors = <Debtor>[];
  for (final entry in byClient.entries) {
    final debtor = _debtorFrom(entry.key, entry.value);
    if (debtor.balanceTiyin > 0) debtors.add(debtor);
  }
  debtors.sort((a, b) => b.balanceTiyin.compareTo(a.balanceTiyin));
  return debtors;
}

Debtor _debtorFrom(String clientId, List<Map<String, dynamic>> rows) {
  final first = rows.first;
  final open = <OpenDebt>[];
  final history = <DebtEntry>[];
  DateTime? last;
  for (final r in rows) {
    final created = _date(r['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0);
    final updated = _date(r['updated_at']) ?? created;
    final balance = _int(r['balance_tiyin']);
    final paid = _int(r['paid_amount_tiyin']);
    history.add(DebtEntry(when: created, isPayment: false, amountTiyin: _int(r['amount_tiyin'])));
    if (paid > 0) history.add(DebtEntry(when: updated, isPayment: true, amountTiyin: -paid));
    if (balance > 0) open.add(OpenDebt(id: r['id'] as String, balanceTiyin: balance, createdAt: created));
    final latest = updated.isAfter(created) ? updated : created;
    if (last == null || latest.isAfter(last)) last = latest;
  }
  open.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  history.sort((a, b) => b.when.compareTo(a.when));
  final rawName = (first['client_name'] as String?)?.trim() ?? '';
  return Debtor(
    clientId: clientId,
    name: rawName.isEmpty ? '—' : rawName,
    phone: (first['client_phone'] as String?) ?? '',
    balanceTiyin: open.fold(0, (s, d) => s + d.balanceTiyin),
    lastActivity: last,
    oldestOpen: open.isEmpty ? null : open.first.createdAt,
    openDebts: List.unmodifiable(open),
    history: List.unmodifiable(history),
  );
}

/// Splits [amountTiyin] across [debts], oldest first, never paying any debt
/// more than it owes. Returns (debt id, amount) pairs; the sum equals
/// [amountTiyin] when it does not exceed the total owed.
List<(String, int)> allocatePayment(List<OpenDebt> debts, int amountTiyin) {
  final parts = <(String, int)>[];
  var left = amountTiyin;
  for (final d in debts) {
    if (left <= 0) break;
    final part = left < d.balanceTiyin ? left : d.balanceTiyin;
    parts.add((d.id, part));
    left -= part;
  }
  return parts;
}
