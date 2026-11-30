import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/ui/palette.dart';

class PinPad extends StatelessWidget {
  const PinPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onSubmit,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onSubmit;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    const labels = [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      'ok',
      '0',
      'del',
    ];
    final wide = MediaQuery.sizeOf(context).width;
    final keySize = wide < 380 ? 64.0 : 72.0;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: keySize * 3 + 32),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1,
          children: [
            for (final label in labels)
              _Key(
                label: label,
                enabled: enabled,
                onTap: !enabled
                    ? null
                    : () {
                        HapticFeedback.lightImpact();
                        if (label == 'del') {
                          onBackspace();
                        } else if (label == 'ok') {
                          onSubmit();
                        } else {
                          onDigit(label);
                        }
                      },
              ),
          ],
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap, required this.enabled});

  final String label;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final primary = label == 'ok';
    final ink = primary
        ? palette.accentDeep
        : (enabled ? palette.paper : palette.mist);
    return Material(
      color: primary ? palette.accent : Colors.transparent,
      shape: CircleBorder(
        side: primary
            ? BorderSide.none
            : BorderSide(color: palette.line, width: 1.5),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Center(
          child: label == 'del'
              ? Icon(Icons.backspace_outlined, color: ink, size: 22)
              : Text(
                  label == 'ok' ? 'OK' : label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
        ),
      ),
    );
  }
}

class PinDots extends StatefulWidget {
  const PinDots({super.key, required this.length, this.shakeTick = 0});

  final int length;
  final int shakeTick;

  @override
  State<PinDots> createState() => PinDotsState();
}

class PinDotsState extends State<PinDots> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(PinDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTick != oldWidget.shakeTick) {
      final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (!reduced) _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        if (!_shake.isAnimating) return child ?? const SizedBox.shrink();
        final t = _shake.value;
        final offset = math.sin(t * math.pi * 5) * (1 - t) * 9;
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 12; i++)
            Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 3.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < widget.length
                    ? palette.accent
                    : Colors.transparent,
                border: Border.all(
                  color: i < widget.length ? palette.accent : palette.line,
                  width: 1.4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
