import 'package:flutter/material.dart';

class NotebookPaper extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color paperColor;
  final Color lineColor;
  final Color marginColor;
  final double lineSpacing;
  final bool showMargin;
  final bool rtl;

  const NotebookPaper({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.paperColor = const Color(0xFFFFFDF5),
    this.lineColor = const Color(0x22000000),
    this.marginColor = const Color(0x33E57373),
    this.lineSpacing = 30,
    this.showMargin = true,
    this.rtl = true,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _NotebookPainter(
              paperColor: paperColor,
              lineColor: lineColor,
              marginColor: marginColor,
              lineSpacing: lineSpacing,
              showMargin: showMargin,
              rtl: rtl,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

class _NotebookPainter extends CustomPainter {
  final Color paperColor;
  final Color lineColor;
  final Color marginColor;
  final double lineSpacing;
  final bool showMargin;
  final bool rtl;

  _NotebookPainter({
    required this.paperColor,
    required this.lineColor,
    required this.marginColor,
    required this.lineSpacing,
    required this.showMargin,
    required this.rtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = paperColor;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.8;
    for (double y = lineSpacing; y < size.height; y += lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    if (showMargin) {
      final marginPaint = Paint()
        ..color = marginColor
        ..strokeWidth = 1.2;
            final double x = rtl ? size.width - 48.0 : 48.0;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), marginPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _NotebookPainter old) =>
      old.paperColor != paperColor ||
      old.lineColor != lineColor ||
      old.marginColor != marginColor ||
      old.lineSpacing != lineSpacing ||
      old.showMargin != showMargin ||
      old.rtl != rtl;
}