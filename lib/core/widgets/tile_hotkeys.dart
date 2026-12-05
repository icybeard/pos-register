import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Makes the F-keys printed on action tiles do what the tile does.
///
/// Tiles showed "F2", "F7"… but nothing listened, and the shell's own F1–F4
/// page shortcuts fired instead (F3 opened Товары for a cashier). This widget
/// registers a [HardwareKeyboard] handler while it is mounted, which runs
/// before focus-based shortcuts, so a tile's key wins on the screen that
/// shows the tile. It only fires while its route is on top (not under a
/// dialog) and only for tiles that are enabled right now.
class TileHotkeys extends StatefulWidget {
  const TileHotkeys({super.key, required this.bindings, required this.child});

  /// Printed hotkey label ("F2", "Esc") → the tile's action; null = disabled.
  final Map<String, VoidCallback?> bindings;
  final Widget child;

  static final Map<String, LogicalKeyboardKey> keys = {
    'Esc': LogicalKeyboardKey.escape,
    'F1': LogicalKeyboardKey.f1,
    'F2': LogicalKeyboardKey.f2,
    'F3': LogicalKeyboardKey.f3,
    'F4': LogicalKeyboardKey.f4,
    'F5': LogicalKeyboardKey.f5,
    'F6': LogicalKeyboardKey.f6,
    'F7': LogicalKeyboardKey.f7,
    'F8': LogicalKeyboardKey.f8,
    'F9': LogicalKeyboardKey.f9,
    'F10': LogicalKeyboardKey.f10,
    'F11': LogicalKeyboardKey.f11,
    'F12': LogicalKeyboardKey.f12,
  };

  @override
  State<TileHotkeys> createState() => _TileHotkeysState();
}

class _TileHotkeysState extends State<TileHotkeys> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    for (final entry in widget.bindings.entries) {
      if (TileHotkeys.keys[entry.key] != event.logicalKey) continue;
      final action = entry.value;
      if (action == null) return false;
      action();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
