import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/core/utils/money.dart';
import 'package:pos_system/features/sales/widgets/x_report_sheet.dart';
import 'package:pos_system/services/sales/shift_service.dart';

class _FakeShifts implements ShiftService {
  _FakeShifts({this.shift, this.rows = const []});

  final Map<String, dynamic>? shift;
  final List<Map<String, dynamic>> rows;

  @override
  Future<Map<String, dynamic>?> byId(String shiftId) async => shift;

  @override
  Future<List<Map<String, dynamic>>> receipts(String shiftId) async => rows;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, ShiftService shifts) async {
  tester.view.physicalSize = const Size(1200, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: XReportSheet(shifts: shifts, shiftId: 's1', cashierName: 'Касса cashier'),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the cash moves and the cash expected in the drawer', (tester) async {
    await _pump(
      tester,
      _FakeShifts(
        shift: {
          'cash_start_tiyin': 1000000,
          'total_deposits_tiyin': 200000,
          'total_withdrawals_tiyin': 50000,
          'expected_cash_tiyin': 1175000,
        },
        rows: [
          {'receipt_number': 1, 'total_amount_tiyin': 25000, 'cash_amount_tiyin': 25000},
        ],
      ),
    );

    expect(find.text('Кассир: Касса cashier · смена не закрывается'), findsOneWidget);
    expect(find.text('ВНЕСЕНИЯ'), findsOneWidget);
    expect(find.text(Money.formatTenge(200000)), findsOneWidget);
    expect(find.text('ИЗЪЯТИЯ'), findsOneWidget);
    expect(find.text('−${Money.formatTenge(50000)}'), findsOneWidget);
    expect(find.text('В КАССЕ'), findsOneWidget);
    expect(find.text(Money.formatTenge(1175000)), findsOneWidget);
  });

  testWidgets('a zero discount or return is not shown as minus zero', (tester) async {
    await _pump(tester, _FakeShifts(shift: const {}, rows: const []));

    expect(find.textContaining('−0'), findsNothing);
    expect(find.textContaining('-0'), findsNothing);
  });

  testWidgets('still shows the receipts when the shift row is gone', (tester) async {
    await _pump(
      tester,
      _FakeShifts(rows: [
        {'receipt_number': 7, 'total_amount_tiyin': 25000, 'cash_amount_tiyin': 25000},
      ]),
    );

    expect(find.text('№7 · Продажа'), findsOneWidget);
    expect(find.text('ВНЕСЕНИЯ'), findsNothing);
  });
}
