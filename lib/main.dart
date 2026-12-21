import 'package:flutter/material.dart';

import 'domain/curve_definition.dart';
import 'domain/protection_calculator.dart';
import 'ui/selectivity_chart.dart';

void main() => runApp(const ProtectionToolsApp());

class ProtectionToolsApp extends StatelessWidget {
  const ProtectionToolsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Protection Tools',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF165D8F),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          isDense: true,
        ),
      ),
      home: const OvercurrentScreen(),
    );
  }
}

enum CurrentReference { secondary, primary }

class OvercurrentScreen extends StatefulWidget {
  const OvercurrentScreen({super.key});

  @override
  State<OvercurrentScreen> createState() => _OvercurrentScreenState();
}

class _OvercurrentScreenState extends State<OvercurrentScreen> {
  final _ctPrimary = TextEditingController(text: '600');
  final _ctSecondary = TextEditingController(text: '5');
  final _injected = TextEditingController(text: '8');
  final _pickup51 = TextEditingController(text: '1');
  final _dial51 = TextEditingController(text: '0.36');
  final _delay51 = TextEditingController(text: '0');
  final _pickup50 = TextEditingController(text: '5');
  final _delay50 = TextEditingController(text: '30');
  var _curve = CurveDefinition.curves[1];
  var _reference = CurrentReference.secondary;

  double _value(TextEditingController controller, [double fallback = 0]) =>
      double.tryParse(controller.text.trim().replaceAll(',', '.')) ?? fallback;

  ProtectionSettings get _settings {
    final primary = _value(_ctPrimary, 600);
    final secondary = _value(_ctSecondary, 5);
    final rtc = secondary > 0 ? primary / secondary : 1;
    double asSecondary(TextEditingController controller) {
      final value = _value(controller);
      return _reference == CurrentReference.primary ? value / rtc : value;
    }

    return ProtectionSettings(
      ctPrimary: primary > 0 ? primary : 600,
      ctSecondary: secondary > 0 ? secondary : 5,
      pickup51: asSecondary(_pickup51),
      timeDial51: _value(_dial51),
      delay51Ms: _value(_delay51),
      pickup50: asSecondary(_pickup50),
      delay50Ms: _value(_delay50),
      curve51: _curve,
    );
  }

  double get _injectedSecondary {
    final settings = _settings;
    final value = _value(_injected);
    return _reference == CurrentReference.primary ? value / settings.rtc : value;
  }

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _ctPrimary,
      _ctSecondary,
      _injected,
      _pickup51,
      _dial51,
      _delay51,
      _pickup50,
      _delay50,
    ]) {
      controller.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final controller in [
      _ctPrimary,
      _ctSecondary,
      _injected,
      _pickup51,
      _dial51,
      _delay51,
      _pickup50,
      _delay50,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    final injected = _injectedSecondary;
    final result = ProtectionCalculator.evaluate(injected, settings);
    final wide = MediaQuery.sizeOf(context).width >= 920;

    final controls = _Controls(
      ctPrimary: _ctPrimary,
      ctSecondary: _ctSecondary,
      injected: _injected,
      pickup51: _pickup51,
      dial51: _dial51,
      delay51: _delay51,
      pickup50: _pickup50,
      delay50: _delay50,
      curve: _curve,
      reference: _reference,
      onCurveChanged: (value) => setState(() => _curve = value),
      onReferenceChanged: (value) => setState(() => _reference = value),
    );
    final chart = _ChartPanel(
      settings: settings,
      injectedSecondary: injected,
      result: result,
      showPrimary: _reference == CurrentReference.primary,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Protection Tools — Curvas 50/51'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 360, child: controls),
                  const SizedBox(width: 16),
                  Expanded(child: chart),
                ],
              )
            : ListView(
                children: [
                  controls,
                  const SizedBox(height: 16),
                  SizedBox(height: 540, child: chart),
                ],
              ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.ctPrimary,
    required this.ctSecondary,
    required this.injected,
    required this.pickup51,
    required this.dial51,
    required this.delay51,
    required this.pickup50,
    required this.delay50,
    required this.curve,
    required this.reference,
    required this.onCurveChanged,
    required this.onReferenceChanged,
  });

  final TextEditingController ctPrimary;
  final TextEditingController ctSecondary;
  final TextEditingController injected;
  final TextEditingController pickup51;
  final TextEditingController dial51;
  final TextEditingController delay51;
  final TextEditingController pickup50;
  final TextEditingController delay50;
  final CurveDefinition curve;
  final CurrentReference reference;
  final ValueChanged<CurveDefinition> onCurveChanged;
  final ValueChanged<CurrentReference> onReferenceChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListView(
        padding: const EdgeInsets.all(16),
        shrinkWrap: true,
        children: [
          Text('Parâmetros gerais', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _field(ctPrimary, 'TC primário', 'A')),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('/'),
              ),
              Expanded(child: _field(ctSecondary, 'TC secundário', 'A')),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedButton<CurrentReference>(
            segments: const [
              ButtonSegment(value: CurrentReference.secondary, label: Text('Secundário')),
              ButtonSegment(value: CurrentReference.primary, label: Text('Primário')),
            ],
            selected: {reference},
            onSelectionChanged: (values) => onReferenceChanged(values.first),
          ),
          const SizedBox(height: 12),
          _field(injected, 'Corrente injetada', 'A'),
          const Divider(height: 32),
          Text('Função 51', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          DropdownButtonFormField<CurveDefinition>(
            initialValue: curve,
            decoration: const InputDecoration(labelText: 'Tipo de curva'),
            items: CurveDefinition.curves
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item.name, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) onCurveChanged(value);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _field(pickup51, 'Pickup 51', 'A')),
              const SizedBox(width: 10),
              Expanded(child: _field(dial51, 'Dial', null)),
            ],
          ),
          const SizedBox(height: 12),
          _field(delay51, 'Delay adicional', 'ms'),
          const Divider(height: 32),
          Text('Função 50', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _field(pickup50, 'Pickup 50', 'A')),
              const SizedBox(width: 10),
              Expanded(child: _field(delay50, 'Delay', 'ms')),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'A função 50 usa dial 0. O delay informado define seu tempo de atuação.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? suffix,
  ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, suffixText: suffix),
    );
  }
}

class _ChartPanel extends StatelessWidget {
  const _ChartPanel({
    required this.settings,
    required this.injectedSecondary,
    required this.result,
    required this.showPrimary,
  });

  final ProtectionSettings settings;
  final double injectedSecondary;
  final OperatingResult result;
  final bool showPrimary;

  @override
  Widget build(BuildContext context) {
    final injectedPrimary = injectedSecondary * settings.rtc;
    final functionName = switch (result.function) {
      OperatingFunction.function50 => '50',
      OperatingFunction.function51 => '51',
      OperatingFunction.none => 'Não atua',
    };
    final time = result.timeSeconds == null
        ? '—'
        : result.timeSeconds! < 1
            ? '${(result.timeSeconds! * 1000).toStringAsFixed(1)} ms'
            : '${result.timeSeconds!.toStringAsFixed(3)} s';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _resultCard(context, 'Corrente secundária', '${injectedSecondary.toStringAsFixed(3)} A'),
                _resultCard(context, 'Corrente primária', '${injectedPrimary.toStringAsFixed(1)} A'),
                _resultCard(context, 'Função', functionName),
                _resultCard(context, 'Tempo resultante', time),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SelectivityChart(
                settings: settings,
                injectedSecondary: injectedSecondary,
                showPrimary: showPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultCard(BuildContext context, String label, String value) {
    return Container(
      width: 170,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
