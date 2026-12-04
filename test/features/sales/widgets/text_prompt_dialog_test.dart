import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/features/sales/widgets/text_prompt_dialog.dart';

void main() {
  Future<String?> run(WidgetTester tester, {String? submitLabel, required Future<void> Function() act}) async {
    String? result = 'unset';
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await TextPromptDialog.show(
            context,
            title: 'Поиск',
            submitLabel: submitLabel,
            fieldBuilder: (_, c, submit) => TextField(
              key: const ValueKey('prompt'),
              controller: c,
              onSubmitted: (_) => submit(),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('prompt')), '4870000000017');
    await act();
    // Run the whole closing animation: the old dialogs crashed here.
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('enter in the field returns the text and closes cleanly', (tester) async {
    final r = await run(tester, act: () => tester.testTextInput.receiveAction(TextInputAction.done));
    expect(r, '4870000000017');
    expect(tester.takeException(), isNull);
    expect(find.byType(TextPromptDialog), findsNothing);
  });

  testWidgets('submit button returns the text, cancel returns null', (tester) async {
    expect(await run(tester, submitLabel: 'OK', act: () => tester.tap(find.text('OK'))), '4870000000017');
    expect(tester.takeException(), isNull);
    expect(await run(tester, submitLabel: 'OK', act: () => tester.tap(find.text('Отмена'))), isNull);
    expect(tester.takeException(), isNull);
  });
}
