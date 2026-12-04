import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/features/sales/widgets/cash_move_dialog.dart';

void main() {
  group('parseTiyin', () {
    test('reads whole tenge, spaces and decimals', () {
      expect(CashMoveDialog.parseTiyin('2000'), 200000);
      expect(CashMoveDialog.parseTiyin('2 000'), 200000);
      expect(CashMoveDialog.parseTiyin('1500,5'), 150050);
      expect(CashMoveDialog.parseTiyin('1500.05'), 150005);
    });

    test('rejects empty, zero, negative and junk', () {
      for (final bad in ['', '0', '-5', 'abc', '1.234', '1,2,3']) {
        expect(CashMoveDialog.parseTiyin(bad), isNull, reason: bad);
      }
    });
  });

  Future<int?> runDialog(WidgetTester tester, {String? type, required String tap}) async {
    int? result = -1;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await CashMoveDialog.show(context, deposit: true),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    if (type != null) {
      await tester.enterText(find.byKey(const ValueKey('cash-move-amount')), type);
    }
    await tester.tap(find.text(tap));
    // Run the whole closing animation: this is where the old dialog crashed.
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('returns the amount in tiyin and closes cleanly', (tester) async {
    expect(await runDialog(tester, type: '2 000', tap: 'Внести'), 200000);
    expect(tester.takeException(), isNull);
    expect(find.byType(CashMoveDialog), findsNothing);
  });

  testWidgets('cancel returns null', (tester) async {
    expect(await runDialog(tester, type: '50', tap: 'Отмена'), isNull);
    expect(tester.takeException(), isNull);
  });
}
