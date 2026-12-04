// The till awaits `Navigator.push(PaymentScreen)` and records the sale with
// the map it gets back. When payment is accepted the screen swaps itself for
// the "paid" confirmation; that swap must hand the payment back, or the till
// sees null ("cancelled") and the paid sale is never saved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/core/feature_flags.dart';
import 'package:pos_system/core/l10n/app_localizations.dart';
import 'package:pos_system/features/sales/screens/payment_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('cash payment returns the payment to the till as soon as it is accepted', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Map<String, dynamic>? returned;
    var completed = false;
    await tester.pumpWidget(Provider<FeatureFlags>.value(
      value: const FeatureFlags(),
      child: MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              returned = await Navigator.of(context).push<Map<String, dynamic>>(
                MaterialPageRoute(
                  builder: (_) => const PaymentScreen(totalTiyin: 25000, vatAmount: 2679, shiftId: 's1', cashierId: 'c1'),
                ),
              );
              completed = true;
            },
            child: const Text('pay'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('pay'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Оплатить'));
    await tester.pumpAndSettle();

    // The "paid" confirmation is showing and the till already has the payment.
    expect(find.text('Новый чек'), findsOneWidget);
    expect(completed, isTrue);
    expect(returned, isNotNull);
    expect(returned!['method'], 'cash');
    expect(returned!['cash'], 25000);
    expect(returned!['change'], 0);

    // "New receipt" just closes the confirmation.
    await tester.tap(find.text('Новый чек'));
    await tester.pumpAndSettle();
    expect(find.text('pay'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
