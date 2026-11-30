import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/ui/palette.dart';

class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onSubmit,
    this.onClear,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onSubmit;
  final VoidCallback? onClear;
  final bool enabled;

  @override
  State<PinPad> createState() => PinPadState();
}

class PinPadState extends State<PinPad> {
  static final _digits = {
    LogicalKeyboardKey.digit0: '0',
    LogicalKeyboardKey.digit1: '1',
    LogicalKeyboardKey.digit2: '2',
    LogicalKeyboardKey.digit3: '3',
    LogicalKeyboardKey.digit4: '4',
    LogicalKeyboardKey.digit5: '5',
    LogicalKeyboardKey.digit6: '6',
    LogicalKeyboardKey.digit7: '7',
    LogicalKeyboardKey.digit8: '8',
    LogicalKeyboardKey.digit9: '9',
    LogicalKeyboardKey.numpad0: '0',
    LogicalKeyboardKey.numpad1: '1',
    LogicalKeyboardKey.numpad2: '2',
    LogicalKeyboardKey.numpad3: '3',
    LogicalKeyboardKey.numpad4: '4',
    LogicalKeyboardKey.numpad5: '5',
    LogicalKeyboardKey.numpad6: '6',
    LogicalKeyboardKey.numpad7: '7',
    LogicalKeyboardKey.numpad8: '8',
    LogicalKeyboardKey.numpad9: '9',
  };

  final _focusNode = FocusNode();
  String? _flash;
  Timer? _flashTimer;

  @override
  void dispose() {
    _flashTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _flashKey(String label) {
    _flashTimer?.cancel();
    setState(() => _flash = label);
    _flashTimer = Timer(const Duration(milliseconds: 130), () {
      if (mounted) setState(() => _flash = null);
    });
  }

  void _press(String label) {
    if (!widget.enabled) return;
    HapticFeedback.lightImpact();
    _flashKey(label);
    if (label == 'del') {
      widget.onBackspace();
    } else if (label == 'ok') {
      widget.onSubmit();
    } else {
      widget.onDigit(label);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!widget.enabled) return KeyEventResult.ignored;
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final digit = _digits[key];
    if (digit != null) {
      _press(digit);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete) {
      _press('del');
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _press('ok');
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      widget.onClear?.call();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyV &&
        (HardwareKeyboard.instance.isControlPressed ||
            HardwareKeyboard.instance.isMetaPressed)) {
      _paste();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty || !mounted || !widget.enabled) return;
    for (final digit in digits.split('')) {
      widget.onDigit(digit);
    }
  }

  void _regainFocusIfIdle() {
    // after a dialog closes or a failed attempt rebuilds the pad, primary
    // focus is often null; reclaim it so typing keeps working. never steal
    // focus from a text field or another focused control.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.enabled) return;
      final primary = FocusManager.instance.primaryFocus;
      if (primary == null && !_focusNode.hasFocus) {
        _focusNode.requestFocus();
      }
    });
  }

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
    _regainFocusIfIdle();
    final wide = MediaQuery.sizeOf(context).width;
    final keySize = wide < 380 ? 64.0 : 72.0;
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Align(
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
                  enabled: widget.enabled,
                  highlighted: _flash == label,
                  onTap: !widget.enabled ? null : () => _press(label),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.onTap,
    required this.enabled,
    this.highlighted = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final primary = label == 'ok';
    final ink = primary
        ? palette.accentDeep
        : (enabled ? palette.paper : palette.mist);
    return Material(
      color: primary
          ? palette.accent
          : highlighted
          ? palette.hover
          : Colors.transparent,
      shape: CircleBorder(
        side: primary
            ? BorderSide.none
            : BorderSide(
                color: highlighted ? palette.accent : palette.line,
                width: 1.5,
              ),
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
                color: i < widget.length ? palette.accent : Colors.transparent,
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
