import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/theme.dart';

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
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: const BorderSide(color: AppColors.line),
    );
    final content = Container(
      decoration: copperEdge
          ? const BoxDecoration(
              border: Border(
                left: BorderSide(color: AppColors.copper, width: 2),
              ),
            )
          : null,
      padding: padding,
      child: child,
    );
    if (onTap == null) {
      return Material(color: AppColors.raised, shape: shape, child: content);
    }
    return Material(
      color: AppColors.raised,
      shape: shape,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        hoverColor: hoverColor ?? AppColors.hover,
        onTap: onTap,
        child: content,
      ),
    );
  }
}
