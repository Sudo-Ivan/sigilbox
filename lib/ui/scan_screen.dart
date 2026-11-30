import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/l10n/l10n.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _scanner = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handled = false;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  void _found(BarcodeCapture capture) {
    if (_handled) return;
    String? raw;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        raw = value;
        break;
      }
    }
    if (raw == null) return;
    _handled = true;
    Navigator.pop(context, raw);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.scanQrTitle)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scanner,
            onDetect: _found,
            errorBuilder: (context, error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    context.l10n.cameraUnavailable,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: palette.mist),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
          const Center(
            child: SizedBox(width: 240, height: 240, child: _Corners()),
          ),
        ],
      ),
    );
  }
}

class _Corners extends StatelessWidget {
  const _Corners();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CornerPainter(accent: context.palette.accent));
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = accent;
    const arm = 26.0;
    const inset = 1.5;
    final w = size.width - inset * 2;
    final h = size.height - inset * 2;
    final path = Path()
      ..moveTo(inset, inset + arm)
      ..lineTo(inset, inset)
      ..lineTo(inset + arm, inset)
      ..moveTo(inset + w - arm, inset)
      ..lineTo(inset + w, inset)
      ..lineTo(inset + w, inset + arm)
      ..moveTo(inset + w, inset + h - arm)
      ..lineTo(inset + w, inset + h)
      ..lineTo(inset + w - arm, inset + h)
      ..moveTo(inset + arm, inset + h)
      ..lineTo(inset, inset + h)
      ..lineTo(inset, inset + h - arm);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.accent != accent;
}
