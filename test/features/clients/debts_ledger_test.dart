import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/features/clients/debts_ledger.dart';

Map<String, dynamic> row(String id, String client, int amount, int paid, String created, {String? name}) => {
      'id': id,
      'client_id': client,
      'client_name': name ?? 'Айгуль Серикова',
      'client_phone': '+7 700 000 00 00',
      'amount_tiyin': amount,
      'paid_amount_tiyin': paid,
      'balance_tiyin': amount - paid,
      'status': amount == paid ? 'settled' : 'open',
      'created_at': created,
      'updated_at': created,
    };

void main() {
  test('groups debts by client, sums open balances, largest first', () {
    final debtors = groupDebtors([
      row('d1', 'c1', 100000, 40000, '2026-11-01T09:00:00Z'),
      row('d2', 'c1', 50000, 0, '2026-11-20T09:00:00Z'),
      row('d3', 'c2', 300000, 0, '2026-12-01T09:00:00Z', name: 'Ерлан'),
      row('d4', 'c3', 20000, 20000, '2026-12-01T09:00:00Z', name: 'Settled'),
    ]);

    expect(debtors.map((d) => d.clientId), ['c2', 'c1']);
    final c1 = debtors[1];
    expect(c1.balanceTiyin, 110000);
    expect(c1.openDebts.map((d) => d.id), ['d1', 'd2']);
    expect(c1.history.where((e) => e.isPayment).single.amountTiyin, -40000);
    expect(c1.shortName, 'Айгуль');
  });

  test('rows without a client are skipped', () {
    expect(groupDebtors([row('d1', '', 1000, 0, '2026-12-01T09:00:00Z')]), isEmpty);
  });

  test('a payment goes to the oldest debts first and never overpays one', () {
    final debts = [
      OpenDebt(id: 'old', balanceTiyin: 60000, createdAt: DateTime(2026, 11, 1)),
      OpenDebt(id: 'new', balanceTiyin: 50000, createdAt: DateTime(2026, 11, 20)),
    ];

    expect(allocatePayment(debts, 30000), [('old', 30000)]);
    expect(allocatePayment(debts, 80000), [('old', 60000), ('new', 20000)]);
    expect(allocatePayment(debts, 110000), [('old', 60000), ('new', 50000)]);
    expect(allocatePayment(debts, 0), isEmpty);
  });
}
