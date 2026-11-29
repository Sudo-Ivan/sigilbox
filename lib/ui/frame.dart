import 'package:material_ui/material_ui.dart';

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.child,
    this.maxWidth = 440,
    this.maxHeight = double.infinity,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final double maxHeight;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: child,
      ),
    );
  }
}

const sheetConstraints = BoxConstraints(maxWidth: 480);
