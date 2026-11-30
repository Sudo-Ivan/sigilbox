import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/ui/palette.dart';

class PopupEntry {
  const PopupEntry({
    required this.value,
    required this.label,
    this.icon,
    this.danger = false,
    this.trailing,
  });

  final String value;
  final String label;
  final IconData? icon;
  final bool danger;
  final Widget? trailing;
}

// Shows a popup menu anchored to the widget that was tapped, falling back to
// a sensible position when the origin context is gone.
Future<T?> showAnchoredPopup<T extends String>(
  BuildContext context,
  List<PopupEntry> entries,
) async {
  final palette = context.palette;
  final renderBox = context.findRenderObject() as RenderBox?;
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
  final Rect origin = renderBox == null
      ? Rect.fromLTWH(overlay.size.width / 2, overlay.size.height / 2, 0, 0)
      : renderBox.localToGlobal(Offset.zero, ancestor: overlay) &
            renderBox.size;
  final navigator = Navigator.of(context);
  bool onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      navigator.pop();
      return true;
    }
    return false;
  }

  HardwareKeyboard.instance.addHandler(onKey);
  try {
    return await showMenu<T>(
      context: context,
      position: RelativeRect.fromRect(origin, Offset.zero & overlay.size),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.line),
      ),
      color: palette.raised,
      items: [
        for (final entry in entries)
          PopupMenuItem<T>(
            value: entry.value as T,
            height: 44,
            child: Row(
              children: [
                if (entry.icon != null) ...[
                  Icon(
                    entry.icon,
                    size: 20,
                    color: entry.danger ? palette.danger : palette.mist,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    entry.label,
                    style: TextStyle(
                      color: entry.danger ? palette.danger : palette.paper,
                    ),
                  ),
                ),
                if (entry.trailing != null) entry.trailing!,
              ],
            ),
          ),
      ],
    );
  } finally {
    HardwareKeyboard.instance.removeHandler(onKey);
  }
}
