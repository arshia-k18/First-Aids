import 'package:flutter/material.dart';

class PatternDotPainter extends CustomPainter {
  final Color color;
  final double spacing;
  final double radius;

  PatternDotPainter({
    required this.color,
    required this.spacing,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final offset = spacing / 2;
    for (double y = 0; y <= size.height; y += spacing) {
      for (double x = 0; x <= size.width; x += spacing) {
        final dx = (x ~/ spacing) % 2 == 1 ? x + offset : x;
        canvas.drawCircle(Offset(dx, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant PatternDotPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.spacing != spacing ||
      oldDelegate.radius != radius;
}

class PatternDiagonalPainter extends CustomPainter {
  final Color color;
  final double spacing;
  final double strokeWidth;

  PatternDiagonalPainter({
    required this.color,
    required this.spacing,
    this.strokeWidth = 0.6,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    for (double d = -size.height; d < size.width; d += spacing) {
      canvas.drawLine(
        Offset(d, size.height),
        Offset(d + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant PatternDiagonalPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.spacing != spacing ||
      oldDelegate.strokeWidth != strokeWidth;
}