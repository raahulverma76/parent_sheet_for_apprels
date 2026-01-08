// lib/calculators/calculators_all.dart
import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Upgraded calculators page with:
/// - icons per calculator (by category)
/// - info button per input (shows bottom sheet help + example)
/// - validation rules (basic numeric checks)
/// - example section for each calculator
/// - explanation / how-it-works text
///
/// Drop this file into lib/calculators and navigate to it from your app.

class CalculatorsPage extends StatelessWidget {
  const CalculatorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final keys = calculatorSpecs.keys.toList()..sort();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Industry Calculators'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          const Text(
            'Select a calculator. Tap a row to open it.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: keys.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, i) {
                final id = keys[i];
                final spec = calculatorSpecs[id]!;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple.shade50,
                    child: Icon(spec.icon, color: Colors.deepPurple),
                  ),
                  title: Text('${id}. ${spec.title}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(spec.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CalculatorDetail(id: id))),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class CalculatorDetail extends StatefulWidget {
  final int id;
  const CalculatorDetail({super.key, required this.id});

  @override
  State<CalculatorDetail> createState() => _CalculatorDetailState();
}

class _CalculatorDetailState extends State<CalculatorDetail> {
  late final CalculatorSpec spec;
  late final List<TextEditingController> ctrls;
  late final List<FocusNode> focusNodes;
  String resultText = '';
  String extraText = '';
  bool showExample = false;

  @override
  void initState() {
    super.initState();
    spec = calculatorSpecs[widget.id]!;
    ctrls = List.generate(spec.inputs.length, (_) => TextEditingController());
    focusNodes = List.generate(spec.inputs.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in ctrls) c.dispose();
    for (final f in focusNodes) f.dispose();
    super.dispose();
  }

  double _parse(int idx) {
    final t = ctrls[idx].text.trim();
    if (t.isEmpty) return double.nan;
    return double.tryParse(t.replaceAll(',', '')) ?? double.nan;
  }

  void _showFieldHelp(int idx) {
    final help = spec.inputHelpers.length > idx ? spec.inputHelpers[idx] : '';
    final example = spec.inputExamples.length > idx ? spec.inputExamples[idx] : '';
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Wrap(children: [
          ListTile(
            leading: Icon(Icons.info_outline, color: Colors.deepPurple),
            title: Text(spec.inputs[idx], style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          if (help.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(help),
          ],
          if (example.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Example: $example', style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          )
        ]),
      ),
    );
  }

  void _calculate() {
    // validation
    for (var i = 0; i < ctrls.length; i++) {
      final rule = spec.validators.length > i ? spec.validators[i] : 'any';
      final val = _parse(i);
      if (val.isNaN) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please enter ${spec.inputs[i]}.')));
        focusNodes[i].requestFocus();
        return;
      }
      if (rule == 'gt0' && !(val > 0)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${spec.inputs[i]} must be greater than 0.')));
        focusNodes[i].requestFocus();
        return;
      }
      if (rule == 'ge0' && !(val >= 0)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${spec.inputs[i]} must be >= 0.')));
        focusNodes[i].requestFocus();
        return;
      }
    }

    final inputs = List<double>.generate(ctrls.length, (i) => _parse(i));
    final res = spec.calculate(inputs);
    setState(() {
      resultText = spec.formatResult(res);
      extraText = spec.explanation;
    });
    // Scroll to result if needed
  }

  Widget _buildField(int i) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: ctrls[i],
            focusNode: focusNodes[i],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: spec.inputs[i],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onSubmitted: (_) => _calculate(),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.info_outline, color: Colors.deepPurple),
          onPressed: () => _showFieldHelp(i),
          tooltip: 'Field help',
        )
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.id}. ${spec.title}'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${widget.id}. ${spec.title}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(spec.description, style: const TextStyle(color: Colors.black87)),
            const SizedBox(height: 14),
            // Input fields
            ...List.generate(spec.inputs.length, (i) => _buildField(i)),
            const SizedBox(height: 10),
            Row(children: [
              ElevatedButton.icon(onPressed: _calculate, icon: const Icon(Icons.calculate), label: const Text('Calculate')),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  for (final c in ctrls) c.clear();
                  setState(() {
                    resultText = '';
                    extraText = '';
                  });
                },
                icon: const Icon(Icons.clear),
                label: const Text('Clear'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade200, foregroundColor: Colors.black87),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => setState(() => showExample = !showExample),
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(showExample ? 'Hide Example' : 'Show Example'),
              )
            ]),
            const SizedBox(height: 18),
            if (resultText.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 6)
                ]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Result', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(resultText, style: const TextStyle(fontSize: 16)),
                ]),
              ),
            const SizedBox(height: 12),
            if (showExample && spec.example.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: Colors.deepPurple.shade50, borderRadius: BorderRadius.circular(8)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Example', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(spec.example),
                ]),
              ),
            Text('How it works', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(extraText.isNotEmpty ? extraText : spec.explanation, style: const TextStyle(color: Colors.black87)),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }
}

/// CalculatorSpec holds ui and logic meta-data.
class CalculatorSpec {
  final String title;
  final List<String> inputs;
  final List<String> inputHelpers; // help per input (short)
  final List<String> inputExamples; // example per input
  final List<String> validators; // 'gt0', 'ge0', or 'any'
  final String description;
  final String explanation; // how it works
  final String example; // full example text
  final double Function(List<double> inputs) calculate;
  final String Function(double value) formatResult;
  final IconData icon;

  CalculatorSpec({
    required this.title,
    required this.inputs,
    required this.inputHelpers,
    required this.inputExamples,
    required this.validators,
    required this.description,
    required this.explanation,
    required this.example,
    required this.calculate,
    required this.formatResult,
    required this.icon,
  });
}

String fmtNum(double v, {int decimals = 2}) => v.isNaN ? '0' : v.toStringAsFixed(decimals);

/// OPTION A icon mapping:
/// - SMV/time -> Icons.timer_outlined
/// - Efficiency/productivity -> Icons.trending_up
/// - Production/capacity -> Icons.factory
/// - Machine -> Icons.precision_manufacturing
/// - Packing/inventory -> Icons.inventory
/// - Costing -> Icons.currency_rupee
/// - Quality -> Icons.verified
/// - Others default -> Icons.calculate

IconData iconForCategory(String cat) {
  switch (cat) {
    case 'smv':
      return Icons.timer_outlined;
    case 'eff':
      return Icons.trending_up;
    case 'prod':
      return Icons.factory;
    case 'machine':
      return Icons.precision_manufacturing;
    case 'packing':
      return Icons.inventory;
    case 'cost':
      return Icons.currency_rupee;
    case 'quality':
      return Icons.verified;
    default:
      return Icons.calculate;
  }
}

/// 25 calculators with input helper text, examples and validators.
/// Keep the input order as expected by the calculation function.
final Map<int, CalculatorSpec> calculatorSpecs = {
  1: CalculatorSpec(
    title: 'SAM / SMV Calculator',
    inputs: ['Standard Minutes per Piece (SMV)', 'Pieces produced'],
    inputHelpers: ['Minutes required per piece (e.g. 5.5)', 'Total pieces produced in the batch (e.g. 1000)'],
    inputExamples: ['5.5', '1000'],
    validators: ['gt0', 'gt0'],
    description: 'Compute total time spent (SMV × pieces).',
    explanation: 'Total Minutes = SMV × Pieces. Use to measure time needed for outputs or compare with available minutes.',
    example: 'If SMV=5.5 and pieces=1000 then total minutes = 5.5 × 1000 = 5500 minutes (91.67 hours).',
    calculate: (inputs) {
      final smv = inputs[0];
      final pieces = inputs[1];
      return smv * pieces;
    },
    formatResult: (v) => 'Total minutes required: ${fmtNum(v)} min (≈ ${fmtNum(v / 60)} hrs)',
    icon: iconForCategory('smv'),
  ),

  2: CalculatorSpec(
    title: 'Line Efficiency Calculator',
    inputs: ['SMV (min/piece)', 'Output pieces', 'Number of operators', 'Working minutes available per operator'],
    inputHelpers: [
      'Standard minutes per piece.',
      'Total pieces produced during the period.',
      'Operators working on the line.',
      'Working minutes available per operator (e.g. 480 for 8 hours).'
    ],
    inputExamples: ['15', '200', '10', '480'],
    validators: ['gt0', 'gt0', 'gt0', 'gt0'],
    description: 'Measures line efficiency as percentage.',
    explanation:
    'Formula: Efficiency% = (Output × SMV) / (Operators × Available minutes) × 100. Interpretation: >80% good, <60% needs improvement.',
    example:
    'SMV=15, Output=200, Operators=10, Minutes=480 -> Efficiency = (200×15)/(10×480)×100 = 62.5%',
    calculate: (inputs) {
      final smv = inputs[0];
      final output = inputs[1];
      final ops = inputs[2];
      final mins = inputs[3];
      final outputMinutes = smv * output;
      final available = ops * mins;
      return (available <= 0) ? 0.0 : (outputMinutes / available) * 100;
    },
    formatResult: (v) => 'Line Efficiency: ${fmtNum(v)} %',
    icon: iconForCategory('eff'),
  ),

  3: CalculatorSpec(
    title: 'Operator Efficiency Calculator',
    inputs: ['Operator output (pieces)', 'Operator SMV (min/piece)', 'Working minutes available'],
    inputHelpers: ['Pieces by operator', 'SMV for that operator', 'Available minutes for the operator'],
    inputExamples: ['50', '12', '480'],
    validators: ['gt0', 'gt0', 'gt0'],
    description: 'Efficiency for single operator.',
    explanation: 'Efficiency% = (Output × SMV) / Available minutes × 100',
    example: 'Output=50, SMV=12, Available=480 -> Efficiency = (50×12)/480×100 = 125% (overperformance or incorrect SMV/data).',
    calculate: (inputs) {
      final output = inputs[0];
      final smv = inputs[1];
      final mins = inputs[2];
      return (mins <= 0) ? 0.0 : ((output * smv) / mins) * 100;
    },
    formatResult: (v) => 'Operator Efficiency: ${fmtNum(v)} %',
    icon: iconForCategory('eff'),
  ),

  4: CalculatorSpec(
    title: 'Production Capacity Calculator',
    inputs: ['SMV (min/piece)', 'Operators', 'Working minutes per shift', 'Shifts per day'],
    inputHelpers: ['SMV min/piece', 'Number of operators', 'Working minutes in a single shift', 'Shifts count per day'],
    inputExamples: ['15', '20', '480', '1'],
    validators: ['gt0', 'gt0', 'gt0', 'gt0'],
    description: 'Calculate theoretical production capacity per day.',
    explanation: 'Capacity = (Operators × Working minutes × Shifts) / SMV (pieces/day). Useful for planning.',
    example: 'SMV=15, Ops=20, Mins=480, Shifts=1 -> (20×480×1)/15 = 640 pieces/day',
    calculate: (inputs) {
      final smv = inputs[0];
      final ops = inputs[1];
      final mins = inputs[2];
      final shifts = inputs[3];
      return (smv <= 0) ? 0.0 : (ops * mins * shifts) / smv;
    },
    formatResult: (v) => 'Production capacity (pieces/day): ${fmtNum(v, decimals: 0)}',
    icon: iconForCategory('prod'),
  ),

  5: CalculatorSpec(
    title: 'Machine Requirement Calculator',
    inputs: ['Daily required pieces', 'SMV (min/piece)', 'Working minutes per machine per day', 'Efficiency % (0-100)'],
    inputHelpers: [
      'Pieces needed per day',
      'SMV in minutes per piece',
      'Working minutes available per machine per day (e.g., 480)',
      'Efficiency percent (e.g., 85)'
    ],
    inputExamples: ['5000', '15', '480', '85'],
    validators: ['gt0', 'gt0', 'gt0', 'gt0'],
    description: 'How many machines you need to meet demand.',
    explanation: 'Required machines = (Daily pieces × SMV) / (Working minutes × efficiency). Round up to whole machines.',
    example:
    'Daily=5000, SMV=15, Mins/machine=480, Efficiency=85% -> totalMinutes=75000, capacityPerMachine=480×0.85=408 -> machines ≈ 183.8 -> round up to 184',
    calculate: (inputs) {
      final daily = inputs[0];
      final smv = inputs[1];
      final minsPerMachine = inputs[2];
      final effPct = inputs[3] / 100.0;
      if (minsPerMachine <= 0 || effPct <= 0) return 0.0;
      final totalMinutesNeeded = daily * smv;
      final capacityPerMachine = minsPerMachine * effPct;
      return (capacityPerMachine <= 0) ? 0.0 : (totalMinutesNeeded / capacityPerMachine);
    },
    formatResult: (v) => 'Machines required (theoretical): ${fmtNum(v, decimals: 1)} (round up in planning)',
    icon: iconForCategory('machine'),
  ),

  6: CalculatorSpec(
    title: 'Takt Time Calculator',
    inputs: ['Available production time per day (minutes)', 'Customer demand (pieces/day)'],
    inputHelpers: ['Total minutes available in day (e.g., 480)', 'Demand pieces per day'],
    inputExamples: ['480', '800'],
    validators: ['gt0', 'gt0'],
    description: 'Takt time = available time / demand.',
    explanation: 'Takt (min/piece) = Available minutes / Demand. Use to set line pace and balancing.',
    example: 'Available=480, Demand=240 -> Takt = 480/240 = 2.0 min/piece',
    calculate: (inputs) {
      final avail = inputs[0];
      final demand = inputs[1];
      return (demand <= 0) ? 0.0 : avail / demand;
    },
    formatResult: (v) => 'Takt Time: ${fmtNum(v)} min/piece',
    icon: iconForCategory('prod'),
  ),

  7: CalculatorSpec(
    title: 'Minutes Produced per Operator (MPO)',
    inputs: ['Total minutes produced (Output × SMV)', 'Number of operators'],
    inputHelpers: ['Total minutes of output (SMV×qty)', 'Number of operators'],
    inputExamples: ['1200', '10'],
    validators: ['gt0', 'gt0'],
    description: 'Minutes produced per operator (workload distribution).',
    explanation: 'MPO = Total Output Minutes / Operators. Use to check operator workload.',
    example: 'TotalMinutes=1200, Operators=10 -> MPO = 120 min/operator',
    calculate: (inputs) {
      final totalMinutes = inputs[0];
      final ops = inputs[1];
      return (ops <= 0) ? 0.0 : totalMinutes / ops;
    },
    formatResult: (v) => 'MPO: ${fmtNum(v)} minutes per operator',
    icon: iconForCategory('smv'),
  ),

  8: CalculatorSpec(
    title: 'Productivity Calculator',
    inputs: ['Actual output (pieces)', 'Planned output (pieces)'],
    inputHelpers: ['Actual pieces produced', 'Planned / target pieces'],
    inputExamples: ['900', '1000'],
    validators: ['gt0', 'gt0'],
    description: 'Productivity ratio actual/planned × 100.',
    explanation: 'Productivity % = (Actual / Planned) × 100. Helps monitor performance.',
    example: 'Actual=900, Planned=1000 -> Productivity = 90%',
    calculate: (inputs) {
      final actual = inputs[0];
      final planned = inputs[1];
      return (planned == 0) ? 0.0 : (actual / planned) * 100;
    },
    formatResult: (v) => 'Productivity: ${fmtNum(v)} %',
    icon: iconForCategory('eff'),
  ),

  9: CalculatorSpec(
    title: 'WIP (Work In Progress) Calculator',
    inputs: ['Daily output (pieces)', 'Process lead time (days)'],
    inputHelpers: ['Output per day', 'Lead time in days'],
    inputExamples: ['500', '7'],
    validators: ['gt0', 'gt0'],
    description: 'Simple WIP = daily output × lead time.',
    explanation: 'WIP = Output per day × Lead time (days). Use to estimate inventory in flow.',
    example: 'Output=500, Lead=7 -> WIP ≈ 3500 pieces in the process',
    calculate: (inputs) => inputs[0] * inputs[1],
    formatResult: (v) => 'WIP pieces (approx): ${fmtNum(v, decimals: 0)}',
    icon: iconForCategory('prod'),
  ),

  10: CalculatorSpec(
    title: 'Cutting Capacity Calculator',
    inputs: ['Marker yield (meters per marker)', 'Cutting time per marker (minutes)', 'Working minutes per day'],
    inputHelpers: ['Meters produced per marker', 'Minutes it takes to cut one marker', 'Available cutting minutes/day'],
    inputExamples: ['200', '60', '480'],
    validators: ['gt0', 'gt0', 'gt0'],
    description: 'Markers/day = working minutes / minutes per marker; capacity = markers × yield.',
    explanation: 'Capacity (meters/day) = (Working minutes / Min per marker) × Marker yield',
    example: 'Yield=200m, MinPerMarker=60, WorkMins=480 -> markers/day=8 -> capacity=1600 meters/day',
    calculate: (inputs) {
      final yieldMeters = inputs[0];
      final minPerMarker = inputs[1];
      final workMins = inputs[2];
      final markersPerDay = (minPerMarker <= 0) ? 0.0 : (workMins / minPerMarker);
      return markersPerDay * yieldMeters;
    },
    formatResult: (v) => 'Cutting capacity (meters/day): ${fmtNum(v)}',
    icon: iconForCategory('prod'),
  ),

  11: CalculatorSpec(
    title: 'Fabric Consumption Calculator',
    inputs: ['Consumption per piece (meters)', 'Number of pieces'],
    inputHelpers: ['Meters consumed per piece', 'Quantity required'],
    inputExamples: ['1.25', '1000'],
    validators: ['gt0', 'gt0'],
    description: 'Total fabric required = consumption × pieces.',
    explanation: 'Also add wastage or marker inefficiency separately. Result in meters.',
    example: 'Consumption=1.25m, Pieces=1000 -> Fabric = 1250 meters',
    calculate: (inputs) => inputs[0] * inputs[1],
    formatResult: (v) => 'Total fabric required: ${fmtNum(v)} meters',
    icon: iconForCategory('cost'),
  ),

  12: CalculatorSpec(
    title: 'Marker Efficiency Calculator',
    inputs: ['Actual marker yield (meters per marker)', 'Theoretical yield (meters)'],
    inputHelpers: ['Actual measured yield', 'Theoretical ideal yield'],
    inputExamples: ['190', '200'],
    validators: ['gt0', 'gt0'],
    description: 'Marker efficiency = actual / theoretical × 100',
    explanation: 'Shows how effective the marker is; aim to maximize yield.',
    example: 'Actual=190, Theoretical=200 -> Efficiency = (190/200)*100 = 95%',
    calculate: (inputs) {
      final actual = inputs[0];
      final theo = inputs[1];
      return (theo <= 0) ? 0.0 : (actual / theo) * 100;
    },
    formatResult: (v) => 'Marker efficiency: ${fmtNum(v)} %',
    icon: iconForCategory('prod'),
  ),

  13: CalculatorSpec(
    title: 'Fabric Cost Calculator',
    inputs: ['Fabric rate (per meter)', 'Total meters'],
    inputHelpers: ['Cost per meter', 'Total meters required'],
    inputExamples: ['150.0', '1250'],
    validators: ['gt0', 'gt0'],
    description: 'Fabric cost = rate × meters.',
    explanation: 'Use this to calculate raw material cost for consumption.',
    example: 'Rate=150, Meters=1250 -> Fabric cost = 187500 (currency units)',
    calculate: (inputs) => inputs[0] * inputs[1],
    formatResult: (v) => 'Fabric cost: ${fmtNum(v, decimals: 2)} (currency units)',
    icon: iconForCategory('cost'),
  ),

  14: CalculatorSpec(
    title: 'Garment Costing Calculator',
    inputs: ['Fabric cost', 'Trims cost', 'Labour cost', 'Overhead cost', 'Quantity'],
    inputHelpers: [
      'Total fabric cost for batch',
      'Total trims cost for batch',
      'Total labor cost for batch',
      'Total overhead cost for batch',
      'Quantity in batch'
    ],
    inputExamples: ['187500', '25000', '30000', '15000', '1000'],
    validators: ['gt0', 'ge0', 'ge0', 'ge0', 'gt0'],
    description: 'Total cost per piece = (Fabric + Trims + Labour + Overhead) / Quantity.',
    explanation: 'Divide batch totals by quantity to get per-piece cost.',
    example:
    'Fabric=187500, Trims=25000, Labour=30000, Overhead=15000, Qty=1000 -> Cost/piece = (187500+25000+30000+15000)/1000 = 247.5',
    calculate: (inputs) {
      final total = inputs[0] + inputs[1] + inputs[2] + inputs[3];
      final qty = inputs[4];
      return (qty <= 0) ? 0.0 : total / qty;
    },
    formatResult: (v) => 'Cost per piece: ${fmtNum(v, decimals: 2)}',
    icon: iconForCategory('cost'),
  ),

  15: CalculatorSpec(
    title: 'Overhead Cost Calculator',
    inputs: ['Total overhead (currency)', 'Allocation base (e.g., monthly hours or units)'],
    inputHelpers: ['Total overhead to allocate', 'Base to allocate across (hours or units)'],
    inputExamples: ['50000', '10000'],
    validators: ['gt0', 'gt0'],
    description: 'Per-unit overhead = total overhead / base.',
    explanation: 'Allocate overhead across the chosen base to compute per-unit overhead.',
    example: 'Overhead=50000, Base=10000 -> Per-unit overhead = 5.0',
    calculate: (inputs) {
      final overhead = inputs[0];
      final base = inputs[1];
      return (base <= 0) ? 0.0 : overhead / base;
    },
    formatResult: (v) => 'Overhead allocation per unit: ${fmtNum(v, decimals: 2)}',
    icon: iconForCategory('cost'),
  ),

  16: CalculatorSpec(
    title: 'Trims Cost Calculator',
    inputs: ['Trims cost per piece', 'Number of pieces'],
    inputHelpers: ['Cost of trims per piece', 'Total pieces'],
    inputExamples: ['12.5', '1000'],
    validators: ['gt0', 'gt0'],
    description: 'Total trims cost = trims per piece × pieces',
    explanation: 'Sum all trims per piece and multiply by quantity.',
    example: 'Trims/pc=12.5, Qty=1000 -> Total trims = 12500',
    calculate: (inputs) => inputs[0] * inputs[1],
    formatResult: (v) => 'Total trims cost: ${fmtNum(v, decimals: 2)}',
    icon: iconForCategory('cost'),
  ),

  17: CalculatorSpec(
    title: 'Wastage Calculator',
    inputs: ['Planned quantity', 'Wastage %'],
    inputHelpers: ['Planned qty', 'Wastage percent expected (e.g. 2.5)'],
    inputExamples: ['1000', '2.5'],
    validators: ['gt0', 'ge0'],
    description: 'Wastage quantity and total to produce.',
    explanation: 'Wastage pieces = planned × (wastage%/100). Total required = planned + wastage.',
    example: 'Planned=1000, Wastage%=2.5 -> Wastage=25 pieces, Total=1025 pieces to produce.',
    calculate: (inputs) {
      final planned = inputs[0];
      final pct = inputs[1] / 100.0;
      return planned * pct;
    },
    formatResult: (v) => 'Wastage pieces: ${fmtNum(v, decimals: 0)} (add to planned order)',
    icon: iconForCategory('prod'),
  ),

  18: CalculatorSpec(
    title: 'Rejection % Calculator',
    inputs: ['Rejected pieces', 'Total inspected'],
    inputHelpers: ['Rejected count', 'Total inspected count'],
    inputExamples: ['5', '500'],
    validators: ['ge0', 'gt0'],
    description: 'Rejection % = rejected / inspected × 100',
    explanation: 'Use QC inspection numbers to compute rejection percentage.',
    example: 'Rejected=5, Inspected=500 -> Rejection% = (5/500)*100 = 1%',
    calculate: (inputs) {
      final rejected = inputs[0];
      final inspected = inputs[1];
      return (inspected <= 0) ? 0.0 : (rejected / inspected) * 100;
    },
    formatResult: (v) => 'Rejection rate: ${fmtNum(v)} %',
    icon: iconForCategory('quality'),
  ),

  19: CalculatorSpec(
    title: 'DHU (Defects per Hundred Units) Calculator',
    inputs: ['Number of defects', 'Total units inspected'],
    inputHelpers: ['Defects found', 'Total units inspected'],
    inputExamples: ['10', '1000'],
    validators: ['ge0', 'gt0'],
    description: 'DHU = (defects / units) × 100',
    explanation: 'Lower is better; use for quality control benchmarking.',
    example: 'Defects=10, Units=1000 -> DHU = (10/1000)*100 = 1%',
    calculate: (inputs) {
      final defects = inputs[0];
      final units = inputs[1];
      return (units <= 0) ? 0.0 : (defects / units) * 100;
    },
    formatResult: (v) => 'DHU: ${fmtNum(v)} %',
    icon: iconForCategory('quality'),
  ),

  20: CalculatorSpec(
    title: 'Quality Score Calculator',
    inputs: ['Quality passes', 'Total inspections'],
    inputHelpers: ['Number of passes', 'Total inspections'],
    inputExamples: ['980', '1000'],
    validators: ['ge0', 'gt0'],
    description: 'Quality score = (passes / total) × 100',
    explanation: 'Gives % of passed inspections.',
    example: 'Passes=980, Total=1000 -> Quality Score = 98%',
    calculate: (inputs) {
      final passes = inputs[0];
      final total = inputs[1];
      return (total <= 0) ? 0.0 : (passes / total) * 100;
    },
    formatResult: (v) => 'Quality Score: ${fmtNum(v)} %',
    icon: iconForCategory('quality'),
  ),

  21: CalculatorSpec(
    title: 'Packing Productivity Calculator',
    inputs: ['Total pieces packed', 'Packers count', 'Working minutes'],
    inputHelpers: ['Total pieces packed', 'Packers count', 'Working minutes used'],
    inputExamples: ['2400', '6', '480'],
    validators: ['gt0', 'gt0', 'gt0'],
    description: 'Pieces per packer per hour.',
    explanation: 'Productivity = (pieces / (packers × minutes)) × 60 => pieces per packer per hour.',
    example: 'Pieces=2400, Packers=6, Minutes=480 -> perHour = (2400/(6*480))*60 = 50 pieces/packer/hour',
    calculate: (inputs) {
      final pieces = inputs[0];
      final packers = inputs[1];
      final mins = inputs[2];
      if (packers <= 0 || mins <= 0) return 0.0;
      final perMinute = pieces / (packers * mins);
      return perMinute * 60;
    },
    formatResult: (v) => 'Packing productivity: ${fmtNum(v)} pieces per packer per hour',
    icon: iconForCategory('packing'),
  ),

  22: CalculatorSpec(
    title: 'Finishing Output Calculator',
    inputs: ['Finishing station rate (pieces/hour)', 'Operators count', 'Working hours'],
    inputHelpers: ['Rate per station (pieces/hour)', 'Operators assigned', 'Working hours'],
    inputExamples: ['60', '3', '8'],
    validators: ['gt0', 'gt0', 'gt0'],
    description: 'Total finishing capacity = rate × operators × hours',
    explanation: 'Useful to size finishing resources.',
    example: 'Rate=60, Operators=3, Hours=8 -> 60×3×8 = 1440 pieces',
    calculate: (inputs) => inputs[0] * inputs[1] * inputs[2],
    formatResult: (v) => 'Finishing capacity (pieces): ${fmtNum(v, decimals: 0)}',
    icon: iconForCategory('prod'),
  ),

  23: CalculatorSpec(
    title: 'IE Manpower Planning Calculator',
    inputs: ['Total workload minutes (SMV×qty)', 'Minutes available per operator per day', 'Days available'],
    inputHelpers: ['Total workload minutes for job', 'Minutes one operator can give per day', 'Days available to complete job'],
    inputExamples: ['15000', '480', '5'],
    validators: ['gt0', 'gt0', 'gt0'],
    description: 'Estimate required operators for a job.',
    explanation: 'Required operators = workload / (minutes per op × days).',
    example: 'Workload=15000, Mins/op/day=480, Days=5 -> Operators = 15000/(480×5) = 6.25 -> round up to 7',
    calculate: (inputs) {
      final workload = inputs[0];
      final minsPerOp = inputs[1];
      final days = inputs[2];
      return (minsPerOp <= 0 || days <= 0) ? 0.0 : workload / (minsPerOp * days);
    },
    formatResult: (v) => 'Operators required (theoretical): ${fmtNum(v, decimals: 1)}',
    icon: iconForCategory('prod'),
  ),

  24: CalculatorSpec(
    title: 'Daily Production Report Calculator',
    inputs: ['Pieces produced', 'Working hours', 'Operators'],
    inputHelpers: ['Pieces produced in the period', 'Working hours', 'Number of operators'],
    inputExamples: ['2400', '8', '10'],
    validators: ['gt0', 'gt0', 'gt0'],
    description: 'Shows pieces per operator and per hour.',
    explanation: 'Pieces per operator = pieces / operators. Pieces per hour = pieces / hours.',
    example: 'Pieces=2400, Hours=8, Ops=10 -> Pieces/op/hour = 2400/(10×8) = 30',
    calculate: (inputs) {
      final pieces = inputs[0];
      final hours = inputs[1];
      final ops = inputs[2];
      return (ops <= 0 || hours <= 0) ? 0.0 : pieces / (ops * hours);
    },
    formatResult: (v) => 'Pieces per operator per hour: ${fmtNum(v)}',
    icon: iconForCategory('prod'),
  ),

  25: CalculatorSpec(
    title: 'Stock & Inventory Aging Calculator',
    inputs: ['Opening stock (units)', 'Received (units)', 'Consumed/sold (units)', 'Days period'],
    inputHelpers: ['Opening stock', 'Received during period', 'Consumed or sold during period', 'Days over which consumption happened'],
    inputExamples: ['10000', '5000', '4000', '30'],
    validators: ['ge0', 'ge0', 'ge0', 'gt0'],
    description: 'Estimate average age of inventory or days of coverage.',
    explanation: 'Closing stock = open + received - consumed. Coverage days = (closing stock ÷ (consumed/days)).',
    example: 'Open=10000, Recv=5000, Consumed=4000, Days=30 -> Closing=11000, DailyCons=4000/30≈133.33 -> Coverage=11000/133.33≈82.5 days',
    calculate: (inputs) {
      final open = inputs[0];
      final recv = inputs[1];
      final consumed = inputs[2];
      final days = inputs[3];
      final closing = open + recv - consumed;
      final dailyCons = consumed / (days <= 0 ? 1 : days);
      return (dailyCons <= 0) ? 0.0 : closing / dailyCons;
    },
    formatResult: (v) => 'Estimated days of stock coverage: ${fmtNum(v)}',
    icon: iconForCategory('packing'),
  ),
};
