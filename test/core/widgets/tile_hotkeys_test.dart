import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/core/widgets/tile_hotkeys.dart';
import 'package:pos_system/features/sales/role_gate.dart';

void main() {
  testWidgets('a printed F-key runs its tile, a disabled tile does not', (tester) async {
    var paid = 0;
    await tester.pumpWidget(MaterialApp(
      home: TileHotkeys(bindings: {'F2': () => paid++, 'F7': null}, child: const SizedBox()),
    ));

    await tester.sendKeyEvent(LogicalKeyboardKey.f2);
    await tester.sendKeyEvent(LogicalKeyboardKey.f7);
    expect(paid, 1);
  });

  testWidgets('keys do nothing while a dialog covers the screen', (tester) async {
    var paid = 0;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TileHotkeys(
          bindings: {'F2': () => paid++},
          child: TextButton(
            onPressed: () => showDialog<void>(context: context, builder: (_) => const Text('dialog')),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.f2);
    expect(paid, 0);
  });

  test('only senior roles approve returns and discounts on their own', () {
    expect(canApproveAlone('cashier'), isFalse);
    for (final role in ['senior_cashier', 'manager', 'admin', 'owner']) {
      expect(canApproveAlone(role), isTrue, reason: role);
    }
  });
}
