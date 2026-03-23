import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

/// Parses SimplISS table QR URL: .../r/:slug/t/:tableId or path /r/slug/t/tableId
({String slug, String tableId})? parseTableQr(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  // Match /r/SLUG/t/TABLE_ID (path or full URL)
  final uri = Uri.tryParse(s);
  final path = uri?.path ?? s;
  final match = RegExp(r'/r/([^/]+)/t/([^/]+)').firstMatch(path);
  if (match == null) return null;
  final slug = match.group(1) ?? '';
  final tableId = match.group(2) ?? '';
  if (slug.isEmpty || tableId.isEmpty) return null;
  return (slug: slug, tableId: tableId);
}

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
  );
  bool _hasScanned = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final code = barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;
    final parsed = parseTableQr(code);
    if (parsed == null) return;
    setState(() => _hasScanned = true);
    if (!mounted) return;
    context.go('/r/${parsed.slug}/t/${parsed.tableId}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan table QR', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // Overlay with cutout
          CustomPaint(
            painter: _ScannerOverlayPainter(),
            child: const SizedBox.expand(),
          ),
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 48,
            left: 24,
            right: 24,
            child: Text(
              'Point your camera at the table QR code',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const boxSize = 260.0;
    final left = (size.width - boxSize) / 2;
    final top = (size.height - boxSize) / 2 - 24;

    final bg = Paint()..color = Colors.black54;
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final hole = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, boxSize, boxSize),
        const Radius.circular(20),
      ));
    final pathWithHole = Path.combine(PathOperation.difference, path, hole);
    canvas.drawPath(pathWithHole, bg);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
