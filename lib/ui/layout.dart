import 'package:material_ui/material_ui.dart';

const double kWideBreakpoint = 720;

bool isWide(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;

bool reducedMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

double clampScale(BuildContext context, double value) {
  final scale = MediaQuery.textScalerOf(context).scale(1);
  return value * scale.clamp(1.0, 1.5);
}
