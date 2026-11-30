import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';

// Centered radio-list picker dialog shared by every settings picker.
Future<T?> pickOption<T>({
  required BuildContext context,
  required String title,
  required List<T> values,
  required T current,
  required String Function(T) label,
  String? Function(T)? subtitle,
  String? Function(T)? fontFamily,
}) {
  final palette = context.palette;
  return showAppDialog<T>(
    context: context,
    maxWidth: 440,
    child: AppDialogFrame(
      title: title,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final value in values)
              InkWell(
                onTap: () => Navigator.pop(context, value),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        value == current
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 20,
                        color: value == current ? palette.accent : palette.mist,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label(value),
                              style: fontFamily?.call(value) != null
                                  ? TextStyle(fontFamily: fontFamily!(value))
                                  : null,
                            ),
                            if (subtitle?.call(value) != null)
                              Text(
                                subtitle!(value)!,
                                style: TextStyle(
                                  color: palette.mist,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}
