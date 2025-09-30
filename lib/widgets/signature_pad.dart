import 'package:flutter/material.dart';
import 'package:flutter_signature_pad/flutter_signature_pad.dart';
import 'dart:ui' as ui;

class SignaturePad extends StatefulWidget {
  final Function(String) onSignatureChanged;

  const SignaturePad({
    super.key,
    required this.onSignatureChanged,
  });

  @override
  SignaturePadState createState() => SignaturePadState();
}

class SignaturePadState extends State<SignaturePad> {
  final GlobalKey<SignatureState> _signatureKey = GlobalKey<SignatureState>();
  bool _hasSignature = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Signature(
          key: _signatureKey,
          color: Theme.of(context).colorScheme.primary,
          strokeWidth: 2.0,
          backgroundPainter: _BackgroundPainter(),
          onSign: () {
            _hasSignature = true;
            _captureSignature();
          },
        ),
      ),
    );
  }

  void _captureSignature() async {
    if (_hasSignature) {
      final signature = _signatureKey.currentState;
      if (signature != null) {
        final data = await signature.getData();
        final bytes = await data.toByteData(format: ui.ImageByteFormat.png);
        if (bytes != null) {
          widget.onSignatureChanged(String.fromCharCodes(bytes.buffer.asUint8List()));
        }
      }
    }
  }

  void clear() {
    _signatureKey.currentState?.clear();
    setState(() {
      _hasSignature = false;
    });
    widget.onSignatureChanged('');
  }
}

class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Draw grid lines
    const double gridSize = 20.0;
    
    // Vertical lines
    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    // Horizontal lines
    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
