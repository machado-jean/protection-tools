import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/protection_calculator.dart';

class SelectivityChart extends StatelessWidget {
  const SelectivityChart({
    super.key,
    required this.settings,
    required this.injectedSecondary,
    required this.showPrimary,
  });

  final ProtectionSettings settings;
  final double injectedSecondary;
  final bool showPrimary;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SelectivityPainter(
        settings: settings,
        injectedSecondary: injectedSecondary,
        showPrimary: showPrimary,
        colors: Theme.of(context).colorScheme,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _SelectivityPainter extends CustomPainter {
  _SelectivityPainter({
    required this.settings,
    required this.injectedSecondary,
    required this.showPrimary,
    required this.colors,
  });

  final ProtectionSettings settings;
  final double injectedSecondary;
  final bool showPrimary;
  final ColorScheme colors;

  double _displayCurrent(double secondary) =>
      showPrimary ? secondary * settings.rtc : secondary;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 68.0;
    const top = 24.0;
    const right = 22.0;
    const bottom = 54.0;
    final plot = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    if (plot.width <= 40 || plot.height <= 40) return;

    final curve = ProtectionCalculator.resultingCurve(settings);
    if (curve.isEmpty) return;

    final currents = curve.map((e) => _displayCurrent(e.current)).toList();
    final injected = _displayCurrent(math.max(injectedSecondary, 0.001));
    var xMin = currents.reduce(math.min) / 1.4;
    var xMax = currents.reduce(math.max) * 1.15;
    xMin = math.min(xMin, injected / 1.4);
    xMax = math.max(xMax, injected * 1.4);
    const yMin = 0.001;
    var yMax = curve.map((e) => e.timeSeconds).reduce(math.max);
    yMax = math.max(10.0, math.min(yMax, 10000.0));

    double lx(double value) => math.log(value) / math.ln10;
    double px(double value) => plot.left +
        (lx(value) - lx(xMin)) / (lx(xMax) - lx(xMin)) * plot.width;
    double py(double value) => plot.bottom -
        (lx(value.clamp(yMin, yMax).toDouble()) - lx(yMin)) /
            (lx(yMax) - lx(yMin)) *
            plot.height;

    final gridPaint = Paint()
      ..color = colors.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = colors.onSurfaceVariant
      ..strokeWidth = 1.3;
    canvas.drawRect(plot, axisPaint..style = PaintingStyle.stroke);

    final xStart = lx(xMin).floor();
    final xEnd = lx(xMax).ceil();
    for (var exponent = xStart; exponent <= xEnd; exponent++) {
      final value = math.pow(10, exponent).toDouble();
      if (value < xMin || value > xMax) continue;
      final x = px(value);
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), gridPaint);
      _label(canvas, _number(value), Offset(x, plot.bottom + 8), center: true);
    }
    for (var exponent = -3; exponent <= lx(yMax).ceil(); exponent++) {
      final value = math.pow(10, exponent).toDouble();
      if (value > yMax) continue;
      final y = py(value);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _label(canvas, _number(value), Offset(plot.left - 8, y - 7), right: true);
    }

    final curvePaint = Paint()
      ..color = colors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path();
    var started = false;
    for (final point in curve) {
      final x = px(_displayCurrent(point.current));
      final y = py(point.timeSeconds);
      if (!started) {
        path.moveTo(x, y);
        started = true;
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, curvePaint);

    // Explicit vertical transition between 51 and 50 at the 50 pickup.
    final transition51 = ProtectionCalculator.time51(settings.pickup50, settings);
    final transition50 = ProtectionCalculator.time50(settings.pickup50, settings);
    if (transition51 != null && transition50 != null) {
      final x = px(_displayCurrent(settings.pickup50));
      canvas.drawLine(
        Offset(x, py(math.max(transition51, yMin))),
        Offset(x, py(math.max(transition50, yMin))),
        curvePaint,
      );
    }

    final markerX = px(injected);
    final markerPaint = Paint()
      ..color = colors.tertiary
      ..strokeWidth = 1.8;
    for (var y = plot.top; y < plot.bottom; y += 10) {
      canvas.drawLine(
        Offset(markerX, y),
        Offset(markerX, math.min(y + 5, plot.bottom)),
        markerPaint,
      );
    }
    final result = ProtectionCalculator.evaluate(injectedSecondary, settings);
    if (result.timeSeconds != null) {
      final markerY = py(math.max(result.timeSeconds!, yMin));
      canvas.drawCircle(Offset(markerX, markerY), 6, markerPaint);
      canvas.drawCircle(
        Offset(markerX, markerY),
        9,
        markerPaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    _label(
      canvas,
      'Corrente (${showPrimary ? 'A primário' : 'A secundário'})',
      Offset(plot.center.dx, size.height - 20),
      center: true,
      bold: true,
    );
    canvas.save();
    canvas.translate(18, plot.center.dy);
    canvas.rotate(-math.pi / 2);
    _label(canvas, 'Tempo (s)', Offset.zero, center: true, bold: true);
    canvas.restore();
  }

  String _number(double value) {
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}k';
    if (value >= 1) return value.toStringAsFixed(value >= 10 ? 0 : 1);
    return value.toStringAsFixed(value >= 0.1 ? 1 : value >= 0.01 ? 2 : 3);
  }

  void _label(
    Canvas canvas,
    String text,
    Offset offset, {
    bool center = false,
    bool right = false,
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 11,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var dx = offset.dx;
    if (center) dx -= painter.width / 2;
    if (right) dx -= painter.width;
    painter.paint(canvas, Offset(dx, offset.dy));
  }

  @override
  bool shouldRepaint(covariant _SelectivityPainter oldDelegate) =>
      oldDelegate.settings != settings ||
      oldDelegate.injectedSecondary != injectedSecondary ||
      oldDelegate.showPrimary != showPrimary;
}
