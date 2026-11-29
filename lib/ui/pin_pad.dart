import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/theme.dart';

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
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            for (final label in labels)
              _Key(
                label: label,
                enabled: enabled,
                onTap: !enabled
                    ? null
                    : () {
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
    final primary = label == 'ok';
    return Material(
      color: primary ? AppColors.copper : AppColors.raised,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Center(
          child: label == 'del'
              ? Icon(
                  Icons.backspace_outlined,
                  color: enabled ? AppColors.paper : AppColors.mist,
                )
              : Text(
                  label == 'ok' ? 'OK' : label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: primary
                        ? AppColors.copperDeep
                        : (enabled ? AppColors.paper : AppColors.mist),
                  ),
                ),
        ),
      ),
    );
  }
}

class PinDots extends StatelessWidget {
  const PinDots({super.key, required this.length});

  final int length;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 12; i++)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < length ? AppColors.copper : AppColors.line,
            ),
          ),
      ],
    );
  }
}
