enum CurveKind { inverse, definiteTime }

class CurveDefinition {
  const CurveDefinition({
    required this.code,
    required this.name,
    required this.kind,
    this.a = 0,
    this.p = 0,
    this.k1 = 0,
    this.b = 0,
    this.q = 1,
    this.k2 = 0,
  });

  final String code;
  final String name;
  final CurveKind kind;
  final double a;
  final double p;
  final double k1;
  final double b;
  final double q;
  final double k2;

  static const curves = <CurveDefinition>[
    CurveDefinition(
      code: 'IEC-SI',
      name: 'IEC Standard Inverse',
      kind: CurveKind.inverse,
      a: 0.14,
      p: 0.02,
    ),
    CurveDefinition(
      code: 'IEC-VI',
      name: 'IEC Very Inverse',
      kind: CurveKind.inverse,
      a: 13.5,
      p: 1,
    ),
    CurveDefinition(
      code: 'IEC-EI',
      name: 'IEC Extremely Inverse',
      kind: CurveKind.inverse,
      a: 80,
      p: 2,
    ),
    CurveDefinition(
      code: 'IEC-LTI',
      name: 'IEC Long-Time Inverse',
      kind: CurveKind.inverse,
      a: 120,
      p: 1,
    ),
    CurveDefinition(
      code: 'IEC-STI',
      name: 'IEC Short-Time Inverse',
      kind: CurveKind.inverse,
      a: 0.05,
      p: 0.04,
    ),
    CurveDefinition(
      code: 'ANSI-MI',
      name: 'ANSI Moderately Inverse',
      kind: CurveKind.inverse,
      a: 0.0515,
      p: 0.02,
      k2: 0.114,
    ),
    CurveDefinition(
      code: 'ANSI-VI',
      name: 'ANSI Very Inverse',
      kind: CurveKind.inverse,
      a: 19.61,
      p: 2,
      k2: 0.491,
    ),
    CurveDefinition(
      code: 'ANSI-EI',
      name: 'ANSI Extremely Inverse',
      kind: CurveKind.inverse,
      a: 28.2,
      p: 2,
      k2: 0.1217,
    ),
  ];
}
