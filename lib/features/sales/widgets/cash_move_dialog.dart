import 'package:flutter/material.dart';

import '../../../core/theme/hifi.dart';

/// Asks for the amount of a cash deposit or withdrawal. Returns the amount
/// in tiyin, or null when cancelled or the input is not a positive amount.
///
/// The dialog owns its text controllers and disposes them when its route is
/// gone. Disposing them from the caller right after `showDialog` returns
/// crashed the register (`_dependents.isEmpty`), because the fields are still
/// on screen during the dialog's closing animation.
class CashMoveDialog extends StatefulWidget {
  const CashMoveDialog({super.key, required this.deposit});

  final bool deposit;

  static Future<int?> show(BuildContext context, {required bool deposit}) =>
      showDialog<int>(
        context: context,
        builder: (_) => CashMoveDialog(deposit: deposit),
      );

  /// "2 000", "2000", "1500,50" and "1500.5" in tenge → tiyin. Null when the
  /// text is not a positive amount with at most two decimals.
  static int? parseTiyin(String text) {
    final cleaned = text.replaceAll(RegExp(r'[\s ]'), '').replaceAll(',', '.');
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
    if (match == null) return null;
    final whole = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    final tiyin = whole * 100 + int.parse(fraction);
    return tiyin > 0 ? tiyin : null;
  }

  @override
  State<CashMoveDialog> createState() => _CashMoveDialogState();
}

class _CashMoveDialogState extends State<CashMoveDialog> {
  final _amount = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, CashMoveDialog.parseTiyin(_amount.text));

  @override
  Widget build(BuildContext context) {
    final deposit = widget.deposit;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Text(
        deposit ? 'Внесение в кассу' : 'Изъятие из кассы',
        style: Hifi.ui(size: 16, weight: FontWeight.w700, color: Hifi.chrome),
      ),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
          key: const ValueKey('cash-move-amount'),
          controller: _amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Сумма', suffixText: '₸'),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'Комментарий (необязательно)'),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(backgroundColor: Hifi.chrome),
          child: Text(deposit ? 'Внести' : 'Изъять'),
        ),
      ],
    );
  }
}
