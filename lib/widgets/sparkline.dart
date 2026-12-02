import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A lightweight line chart with a soft gradient fill.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.data,
    required this.color,
    this.strokeWidth = 1.6,
    this.fill = true,
  });

  final List<double> data;
  final Color color;
  final double strokeWidth;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SparklinePainter(data, color, strokeWidth, fill),
      size: Size.infinite,
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.data, this.color, this.strokeWidth, this.fill);

  final List<double> data;
  final Color color;
  final double strokeWidth;
  final bool fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2 || size.isEmpty) return;

    final minV = data.reduce(math.min);
    final maxV = data.reduce(math.max);
    final range = (maxV - minV) == 0 ? 1 : maxV - minV;
    final pad = strokeWidth;
    final h = size.height - pad * 2;
    final dx = size.width / (data.length - 1);

    final line = Path();
    for (var i = 0; i < data.length; i++) {
      final x = i * dx;
      final y = pad + h - ((data[i] - minV) / range) * h;
      i == 0 ? line.moveTo(x, y) : line.lineTo(x, y);
    }

    if (fill) {
      final area = Path.from(line)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }

    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.data != data ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.fill != fill;
}
