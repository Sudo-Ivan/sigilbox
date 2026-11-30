import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/ui/palette.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 18,
    this.copperEdge = false,
    this.onTap,
    this.hoverColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final bool copperEdge;
  final VoidCallback? onTap;
  final Color? hoverColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: palette.line),
    );
    final content = Container(
      decoration: copperEdge
          ? BoxDecoration(
              border: Border(
                left: BorderSide(color: palette.accent, width: 2),
              ),
            )
          : null,
      padding: padding,
      child: child,
    );
    if (onTap == null) {
      return Material(color: palette.raised, shape: shape, child: content);
    }
    return Material(
      color: palette.raised,
      shape: shape,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        hoverColor: hoverColor ?? palette.hover,
        onTap: onTap,
        child: content,
      ),
    );
  }
}
