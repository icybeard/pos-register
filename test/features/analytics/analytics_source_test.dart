import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/features/analytics/analytics_source.dart';

void main() {
  test('sales cards keep the periods that loaded and skip the ones that failed', () {
    final cards = salesCards(
      today: {'total_sales_tiyin': 150000, 'receipt_count': 3},
      month: {'total_sales_tiyin': 9000000, 'receipt_count': 120},
    )!;
    expect(cards['today_total'], 150000);
    expect(cards['month_count'], 120);
    expect(cards.containsKey('week_total'), isFalse);
    expect(salesCards(), isNull);
  });

  test('debt totals count open debts and sum owed and paid', () {
    final totals = debtTotals([
      {'status': 'open', 'balance_tiyin': 60000, 'paid_amount_tiyin': 40000},
      {'status': 'settled', 'balance_tiyin': 0, 'paid_amount_tiyin': 25000},
    ]);
    expect(totals, {'open_count': 1, 'total_outstanding': 60000, 'total_paid': 65000});
  });
}
