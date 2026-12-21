import 'package:flutter_test/flutter_test.dart';
import 'package:protection_tools/domain/curve_definition.dart';
import 'package:protection_tools/domain/protection_calculator.dart';

void main() {
  final settings = ProtectionSettings(
    ctPrimary: 600,
    ctSecondary: 5,
    pickup51: 1,
    timeDial51: 0.36,
    delay51Ms: 0,
    pickup50: 5,
    delay50Ms: 30,
    curve51: CurveDefinition.curves[1],
  );

  test('não atua abaixo do pickup 51', () {
    final result = ProtectionCalculator.evaluate(0.9, settings);
    expect(result.function, OperatingFunction.none);
  });

  test('atua pela função 51 entre os pickups', () {
    final result = ProtectionCalculator.evaluate(2, settings);
    expect(result.function, OperatingFunction.function51);
    expect(result.timeSeconds, closeTo(4.86, 0.001));
  });

  test('atua pela função 50 acima do pickup instantâneo', () {
    final result = ProtectionCalculator.evaluate(8, settings);
    expect(result.function, OperatingFunction.function50);
    expect(result.timeSeconds, closeTo(0.03, 0.000001));
  });

  test('delay adicional é somado à função 51', () {
    final delayed = ProtectionSettings(
      ctPrimary: 600,
      ctSecondary: 5,
      pickup51: 1,
      timeDial51: 0.36,
      delay51Ms: 100,
      pickup50: 50,
      delay50Ms: 0,
      curve51: CurveDefinition.curves[1],
    );
    expect(
      ProtectionCalculator.time51(2, delayed),
      closeTo(4.96, 0.001),
    );
  });
}
