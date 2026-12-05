import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show DateTimeRange;

import '../../core/utils/almaty_day.dart';
import '../../services/api_client.dart';

/// Everything «Аналитика» shows, already in the shape its widgets read.
class AnalyticsData {
  const AnalyticsData({
    required this.sales,
    required this.payments,
    required this.topProducts,
    required this.cashiers,
    required this.alerts,
    required this.debts,
    required this.averageTiyin,
    required this.receiptCount,
  });

  /// `today_total`, `today_count`, `yesterday_*`, `week_*`, `month_*`.
  final Map<String, dynamic>? sales;

  /// `cash`, `card`, `qr` in tiyin for the chosen period.
  final Map<String, dynamic>? payments;

  /// `{name, total_revenue, quantity_sold}`, best first.
  final List<Map<String, dynamic>> topProducts;

  /// `{cashier_name, total, receipt_count}`, best first.
  final List<Map<String, dynamic>> cashiers;

  /// `{name, current_qty, is_zero}`: out of stock first, then low.
  final List<Map<String, dynamic>> alerts;

  /// `{open_count, total_outstanding, total_paid}`.
  final Map<String, dynamic>? debts;

  final int averageTiyin;
  final int receiptCount;
}

/// Reads the server's real analytics endpoints (sales-summary, top-products,
/// cashier-sales, stock-on-hand, debts) and maps them for the screen.
///
/// Each call fails on its own: a section whose call fails comes back empty
/// instead of blanking the whole page.
class AnalyticsSource {
  AnalyticsSource(this.api);

  final ApiClient api;

  Future<AnalyticsData> load({DateTimeRange? range, DateTime? utcNow}) async {
    final today = almatyMidnight(almatyNow(utcNow));
    final tomorrow = today.add(const Duration(days: 1));
    final monthStart = DateTime(today.year, today.month);
    final (from, until) = range == null
        ? (monthStart, tomorrow)
        : (almatyMidnight(range.start), almatyMidnight(range.end).add(const Duration(days: 1)));

    final results = await Future.wait<Map<String, dynamic>?>([
      _try('today', () => api.salesSummary(today, tomorrow)),
      _try('yesterday', () => api.salesSummary(today.subtract(const Duration(days: 1)), today)),
      _try('week', () => api.salesSummary(today.subtract(const Duration(days: 6)), tomorrow)),
      _try('month', () => api.salesSummary(monthStart, tomorrow)),
      _try('period', () => api.salesSummary(from, until)),
      _try('top', () => api.topProducts(from, until, limit: 20)),
      _try('cashiers', () => api.cashierSales(from, until)),
      _try('out', () => api.stockOnHand(status: 'out')),
      _try('low', () => api.stockOnHand(status: 'low')),
      _try('debts', () => api.listDebts(status: 'all')),
    ]);
    final [todayS, yesterdayS, weekS, monthS, periodS, top, cashiers, out, low, debts] = results;
    final count = _int(periodS?['receipt_count']);
    return AnalyticsData(
      sales: salesCards(today: todayS, yesterday: yesterdayS, week: weekS, month: monthS),
      payments: periodS == null
          ? null
          : {
              'cash': periodS['total_cash_tiyin'],
              'card': periodS['total_card_tiyin'],
              'qr': periodS['total_qr_tiyin'],
            },
      topProducts: _rows(top, 'rows')
          .map((r) => {
                'name': r['product_name'],
                'total_revenue': r['revenue_tiyin'],
                'quantity_sold': r['units_sold'],
              })
          .toList(),
      cashiers: _rows(cashiers, 'rows')
          .map((r) => {'cashier_name': r['name'], 'total': r['total_sales_tiyin'], 'receipt_count': r['receipt_count']})
          .toList(),
      alerts: [
        for (final r in _rows(out, 'items')) {'name': r['product_name'], 'current_qty': r['quantity'], 'is_zero': true},
        for (final r in _rows(low, 'items')) {'name': r['product_name'], 'current_qty': r['quantity'], 'is_zero': false},
      ],
      debts: debts == null ? null : debtTotals(_rows(debts, 'debts')),
      averageTiyin: count == 0 ? 0 : _int(periodS?['total_sales_tiyin']) ~/ count,
      receiptCount: count,
    );
  }

  Future<Map<String, dynamic>?> _try(String what, Future<Map<String, dynamic>> Function() call) async {
    try {
      return await call();
    } on Exception catch (e) {
      debugPrint('Analytics $what failed: $e');
      return null;
    }
  }
}

int _int(Object? v) => v is num ? v.toInt() : 0;

List<Map<String, dynamic>> _rows(Map<String, dynamic>? resp, String key) =>
    (resp?[key] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();

/// The four top cards. A period whose call failed shows nothing rather
/// than a misleading 0 ₸; all four failing hides the row.
@visibleForTesting
Map<String, dynamic>? salesCards({
  Map<String, dynamic>? today,
  Map<String, dynamic>? yesterday,
  Map<String, dynamic>? week,
  Map<String, dynamic>? month,
}) {
  final periods = {'today': today, 'yesterday': yesterday, 'week': week, 'month': month};
  if (periods.values.every((p) => p == null)) return null;
  return {
    for (final e in periods.entries)
      if (e.value != null) ...{
        '${e.key}_total': _int(e.value!['total_sales_tiyin']),
        '${e.key}_count': _int(e.value!['receipt_count']),
      },
  };
}

/// Open count, still owed, and paid so far, from `GET /api/debts?status=all`.
@visibleForTesting
Map<String, dynamic> debtTotals(List<Map<String, dynamic>> debts) => {
      'open_count': debts.where((d) => d['status'] == 'open').length,
      'total_outstanding': debts.fold<int>(0, (s, d) => s + _int(d['balance_tiyin'])),
      'total_paid': debts.fold<int>(0, (s, d) => s + _int(d['paid_amount_tiyin'])),
    };
