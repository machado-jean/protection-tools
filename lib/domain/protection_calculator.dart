import 'dart:math' as math;

import 'curve_definition.dart';

class ProtectionSettings {
  const ProtectionSettings({
    required this.ctPrimary,
    required this.ctSecondary,
    required this.pickup51,
    required this.timeDial51,
    required this.delay51Ms,
    required this.pickup50,
    required this.delay50Ms,
    required this.curve51,
  });

  final double ctPrimary;
  final double ctSecondary;
  final double pickup51;
  final double timeDial51;
  final double delay51Ms;
  final double pickup50;
  final double delay50Ms;
  final CurveDefinition curve51;

  double get rtc => ctPrimary / ctSecondary;
}

enum OperatingFunction { none, function51, function50 }

class OperatingResult {
  const OperatingResult({
    required this.function,
    required this.timeSeconds,
    required this.time51Seconds,
    required this.time50Seconds,
  });

  final OperatingFunction function;
  final double? timeSeconds;
  final double? time51Seconds;
  final double? time50Seconds;
}

class CurvePoint {
  const CurvePoint(this.current, this.timeSeconds);

  final double current;
  final double timeSeconds;
}

class ProtectionCalculator {
  static double? time51(
    double currentSecondary,
    ProtectionSettings settings,
  ) {
    if (currentSecondary <= settings.pickup51 ||
        settings.pickup51 <= 0 ||
        settings.timeDial51 < 0) {
      return null;
    }

    final multiple = currentSecondary / settings.pickup51;
    final curve = settings.curve51;
    final denominator = math.pow(multiple, curve.p) - curve.q;
    if (denominator <= 0) return null;

    final curveTime =
        ((curve.a * settings.timeDial51 + curve.k1) / denominator) +
        curve.b * settings.timeDial51 +
        curve.k2;
    return math.max(0.0, curveTime + settings.delay51Ms / 1000);
  }

  static double? time50(
    double currentSecondary,
    ProtectionSettings settings,
  ) {
    if (settings.pickup50 <= 0 || currentSecondary < settings.pickup50) {
      return null;
    }
    return math.max(0.0, settings.delay50Ms / 1000);
  }

  static OperatingResult evaluate(
    double currentSecondary,
    ProtectionSettings settings,
  ) {
    final t51 = time51(currentSecondary, settings);
    final t50 = time50(currentSecondary, settings);

    if (t51 == null && t50 == null) {
      return const OperatingResult(
        function: OperatingFunction.none,
        timeSeconds: null,
        time51Seconds: null,
        time50Seconds: null,
      );
    }
    if (t50 != null && (t51 == null || t50 <= t51)) {
      return OperatingResult(
        function: OperatingFunction.function50,
        timeSeconds: t50,
        time51Seconds: t51,
        time50Seconds: t50,
      );
    }
    return OperatingResult(
      function: OperatingFunction.function51,
      timeSeconds: t51,
      time51Seconds: t51,
      time50Seconds: t50,
    );
  }

  static List<CurvePoint> resultingCurve(
    ProtectionSettings settings, {
    int samples = 280,
  }) {
    final minCurrent = math.max(settings.pickup51 * 1.001, 0.001);
    final maxCurrent = math.max(
      math.max(settings.pickup50 * 20, settings.pickup51 * 100),
      minCurrent * 10,
    );
    final start = math.log(minCurrent);
    final span = math.log(maxCurrent) - start;
    final points = <CurvePoint>[];

    for (var i = 0; i < samples; i++) {
      final current = math.exp(start + span * i / (samples - 1));
      final result = evaluate(current, settings);
      if (result.timeSeconds != null) {
        points.add(CurvePoint(current, math.max(result.timeSeconds!, 0.001)));
      }
    }
    return points;
  }
}
