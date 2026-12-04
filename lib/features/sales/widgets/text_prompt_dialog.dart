import 'package:flutter/material.dart';

import '../../../core/theme/hifi.dart';

/// Builds the dialog's input. Call [submit] to close the dialog with the
/// field's current text.
typedef TextPromptFieldBuilder = Widget Function(
  BuildContext context,
  TextEditingController controller,
  VoidCallback submit,
);

/// A one-field dialog that returns the entered text, or null when cancelled.
///
/// The dialog owns its [TextEditingController] and disposes it only when its
/// route is gone. Disposing it from the caller as soon as `showDialog`
/// completes crashed the register (`_dependents.isEmpty`), because the field
/// is still on screen during the closing animation.
class TextPromptDialog extends StatefulWidget {
  const TextPromptDialog({
    super.key,
    required this.title,
    required this.fieldBuilder,
    this.submitLabel,
    this.width,
  });

  final String title;
  final TextPromptFieldBuilder fieldBuilder;

  /// Label of the confirm button. Null shows no buttons: the field submits.
  final String? submitLabel;
  final double? width;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required TextPromptFieldBuilder fieldBuilder,
    String? submitLabel,
    double? width,
  }) =>
      showDialog<String>(
        context: context,
        builder: (_) => TextPromptDialog(
          title: title,
          fieldBuilder: fieldBuilder,
          submitLabel: submitLabel,
          width: width,
        ),
      );

  @override
  State<TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<TextPromptDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text);

  @override
  Widget build(BuildContext context) {
    final field = widget.fieldBuilder(context, _controller, _submit);
    final label = widget.submitLabel;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Text(widget.title, style: Hifi.ui(size: 16, weight: FontWeight.w700, color: Hifi.chrome)),
      content: widget.width == null ? field : SizedBox(width: widget.width, child: field),
      actions: label == null
          ? null
          : [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
              ElevatedButton(onPressed: _submit, child: Text(label)),
            ],
    );
  }
}
