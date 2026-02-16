
// =================================================================
// 🎨 CUSTOM PAINTER FOR SUN ARC
// =================================================================
import 'package:flutter/material.dart';

class SunArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.orange.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Draw a gentle arc from left bottom to right bottom
    path.moveTo(0, size.height);
    path.quadraticBezierTo(size.width / 2, 0, size.width, size.height);
    canvas.drawPath(path, paint);

    // Draw Sun Position (Static for now, usually calculated by time)
    final sunPaint = Paint()..color = Colors.orange;
    canvas.drawCircle(Offset(size.width / 2, size.height * 0.25), 6, sunPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
