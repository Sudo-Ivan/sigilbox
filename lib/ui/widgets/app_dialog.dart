import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/l10n/l10n.dart';

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required Widget child,
  double maxWidth = 480,
  double? maxHeight,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxHeight ?? MediaQuery.sizeOf(context).height - 48,
        ),
        child: child,
      ),
    ),
  );
}

class AppDialogFrame extends StatelessWidget {
  const AppDialogFrame({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        Flexible(child: child),
        if (actions != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actions!,
            ),
          ),
      ],
    );
  }
}

Future<bool?> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  String? confirm,
  bool danger = true,
}) {
  final palette = context.palette;
  return showAppDialog<bool>(
    context: context,
    child: AppDialogFrame(
      title: title,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            confirm ?? context.l10n.delete,
            style: TextStyle(color: danger ? palette.danger : palette.accent),
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Text(body, style: TextStyle(color: palette.mist)),
      ),
    ),
  );
}
