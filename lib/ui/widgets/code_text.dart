import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/theme.dart';

class CodeText extends StatelessWidget {
  const CodeText(this.code, {super.key, this.hidden = false, this.size = 26});

  final String code;
  final bool hidden;
  final double size;

  @override
  Widget build(BuildContext context) {
    final text = hidden ? '••••••' : code;
    return AnimatedSwitcher(
      duration: reducedMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      child: Text(
        text,
        key: ValueKey(text),
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          color: hidden ? AppColors.mist : AppColors.paper,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

bool reducedMotionOf(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;
