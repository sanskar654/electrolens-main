import 'package:flutter/material.dart';

class ScanlinePainter extends CustomPainter {
  final double progress;
  final Color color;

  ScanlinePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.15)
      ..strokeWidth = 2;

    // Draw horizontal scanlines
    for (double i = 0; i < size.height; i += 8) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }

    // Moving scanline
    final activePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(0), color.withOpacity(0.5), color.withOpacity(0)],
      ).createShader(Rect.fromLTWH(0, progress * size.height - 50, size.width, 100));

    canvas.drawRect(Rect.fromLTWH(0, progress * size.height - 50, size.width, 100), activePaint);
  }

  @override
  bool shouldRepaint(covariant ScanlinePainter oldDelegate) => oldDelegate.progress != progress;
}
