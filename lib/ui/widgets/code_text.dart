import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/palette.dart';

class CodeText extends StatelessWidget {
  const CodeText(this.code, {super.key, this.hidden = false, this.size});

  final String code;
  final bool hidden;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = hidden ? '••••••' : code;
    return AnimatedSwitcher(
      duration: reducedMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      child: Text(
        text,
        key: ValueKey(text),
        style: TextStyle(
          fontSize: size ?? context.sigilStyle.codeSize,
          fontFamily: context.sigilStyle.codeFontFamily,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          color: hidden ? palette.mist : palette.paper,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
