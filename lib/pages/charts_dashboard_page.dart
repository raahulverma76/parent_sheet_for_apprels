import 'dart:typed_data';
import 'dart:math';
import 'package:excel/excel.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Charts dashboard page — shows:
/// 1) Merchant vs GRAND TOTAL (vertical bar)
/// 2) Fabric vs GRAND TOTAL (pie)
/// 3) Vendor vs GRAND TOTAL (pie)
/// 4) Section vs GRAND TOTAL (horizontal bars)
///
/// Route args: { 'excel': Excel, 'sheet': String }
class ChartsDashboardPage extends StatefulWidget {
  const ChartsDashboardPage({super.key});

  @override
  State<ChartsDashboardPage> createState() => _ChartsDashboardPageState();
}

class _ChartsDashboardPageState extends State<ChartsDashboardPage> {
  late Excel excel;
  late Sheet sheet;
  List<Map<String, dynamic>> rows = [];

  // header keys (exact names from your sheet)
  static const String KEY_MERCHANT = 'MARCHANT';
  static const String KEY_FABRIC = 'FABRIC';
  static const String KEY_VENDOR = 'VENDOR';
  static const String KEY_SECTION = 'SECTION';
  static const String KEY_QTY = 'GRAND TOTAL';

  bool loaded = false;
  String error = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;

    final args = ModalRoute.of(context)!.settings.arguments as Map?;
    if (args == null) {
      setState(() => error = "No data provided to ChartsDashboardPage.");
      return;
    }

    // Expect UploadPage to pass a repaired Excel object under 'excel'
    final Excel? excelArg = args['excel'] as Excel?;
    final String? sheetName = args['sheet'] as String?;

    if (excelArg == null || sheetName == null) {
      setState(() => error = "Invalid arguments. Provide 'excel' and 'sheet'.");
      return;
    }

    excel = excelArg;

    final table = excel.tables[sheetName];
    if (table == null) {
      setState(() => error = "Sheet '$sheetName' not found in workbook.");
      return;
    }

    sheet = table;

    try {
      parseSheet();
      loaded = true;
    } catch (e) {
      setState(() => error = "Failed to parse sheet: $e");
    }
  }

  void parseSheet() {
    rows.clear();

    // If sheet has no rows -> nothing to do
    if (sheet.rows.isEmpty) return;

    // We assume headers are on second row like your code indicated (index 1).
    // If that's not always true, change this index accordingly.
    final headerIndex = 1;
    if (sheet.rows.length <= headerIndex) return;

    final headers = sheet.rows[headerIndex]
        .map((cell) => (cell?.value?.toString() ?? "").trim())
        .toList();

    for (int r = headerIndex + 1; r < sheet.rows.length; r++) {
      final excelRow = sheet.rows[r];
      final rowMap = <String, dynamic>{};

      for (int c = 0; c < headers.length; c++) {
        final header = headers[c];
        final value = (c < excelRow.length) ? excelRow[c]?.value : "";
        rowMap[header] = value;
      }

      // only add non-empty rows
      if (rowMap.values.any((v) => v.toString().trim().isNotEmpty)) {
        rows.add(rowMap);
      }
    }
  }

  // Helper: sum map by keyColumn -> double sum of KEY_QTY
  Map<String, double> aggregate(String keyColumn) {
    final Map<String, double> out = {};
    for (final r in rows) {
      final key = (r[keyColumn] ?? '').toString().trim();
      if (key.isEmpty) continue;
      final qtyRaw = r[KEY_QTY] ?? r[KEY_QTY.toLowerCase()] ?? '0';
      final qty = _toDouble(qtyRaw);
      out[key] = (out[key] ?? 0) + qty;
    }
    return out;
  }

  double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    final s = v.toString().replaceAll(',', '').trim();
    return double.tryParse(s) ?? 0.0;
  }

  // Keep top N by value (others aggregated into "Others")
  Map<String, double> topNMap(Map<String, double> m, int topN) {
    final entries = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    if (entries.length <= topN) return Map.fromEntries(entries);
    final topEntries = entries.sublist(0, topN);
    final others = entries.sublist(topN).fold(0.0, (s, e) => s + e.value);
    final result = Map<String, double>.fromEntries(topEntries);
    result['Others'] = (result['Others'] ?? 0) + others;
    return result;
  }

  // -----------------------
  // Chart builders (fl_chart)
  // -----------------------

  Widget buildMerchantBarChart() {
    final data = aggregate(KEY_MERCHANT);
    if (data.isEmpty) return buildEmptyCard("Merchant Wise Qty");

    final limited = topNMap(data, 12);
    final items = limited.entries.toList();

    final maxY = (items.map((e) => e.value).fold(0.0, max) * 1.15)
        .clamp(1.0, double.infinity);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Merchant vs GRAND TOTAL",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // ------------ BAR CHART ------------
            SizedBox(
              height: 320,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  barGroups: List.generate(items.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: items[i].value,
                          width: 18,
                          color: Colors.deepPurple,
                        ),
                      ],
                      showingTooltipIndicators: const [0],
                    );
                  }),

                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 60,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= items.length) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                items[idx].key,
                                style: const TextStyle(fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        interval: max(1, maxY / 4),
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),

                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: false),

                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBorder: BorderSide(color: Colors.white, width: 1),

                      getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                          BarTooltipItem(
                            rod.toY.toString(),
                            const TextStyle(color: Colors.white),
                          ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // ------------ LEGEND ------------
            Wrap(
              spacing: 8,
              children: items
                  .map(
                    (e) => Chip(
                  label: Text("${e.key} (${_fmtNum(e.value)})"),
                ),
              )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFabricPieChart() {
    final data = aggregate(KEY_FABRIC);
    if (data.isEmpty) return buildEmptyCard("Fabric Wise Qty");

    final limited = topNMap(data, 8);
    final items = limited.entries.toList();
    final total = items.fold(0.0, (s, e) => s + e.value).clamp(1.0, double.infinity);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Fabric vs GRAND TOTAL (Top fabrics)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 320,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 36,
                sections: List.generate(items.length, (i) {
                  final e = items[i];
                  final pct = (e.value / total) * 100;
                  final color = Colors.primaries[i % Colors.primaries.length];
                  return PieChartSectionData(
                    color: color,
                    value: e.value,
                    title: "${e.key}\n${pct.toStringAsFixed(1)}%",
                    radius: 80,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: List.generate(items.length, (i) {
              final e = items[i];
              return Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 12, height: 12, color: Colors.primaries[i % Colors.primaries.length]),
                const SizedBox(width: 6),
                Text("${e.key} (${_fmtNum(e.value)})"),
              ]);
            }),
          ),
        ]),
      ),
    );
  }

  Widget buildVendorPieChart() {
    final data = aggregate(KEY_VENDOR);
    if (data.isEmpty) return buildEmptyCard("Vendor Wise Qty");

    final limited = topNMap(data, 8);
    final items = limited.entries.toList();
    final total = items.fold(0.0, (s, e) => s + e.value).clamp(1.0, double.infinity);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Vendor vs GRAND TOTAL (Top vendors)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 320,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 36,
                sections: List.generate(items.length, (i) {
                  final e = items[i];
                  final pct = (e.value / total) * 100;
                  final color = Colors.accents[i % Colors.accents.length];
                  return PieChartSectionData(
                    color: color,
                    value: e.value,
                    title: "${pct.toStringAsFixed(1)}%",
                    radius: 70,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(items.length, (i) {
              final e = items[i];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(children: [
                  Container(width: 12, height: 12, color: Colors.accents[i % Colors.accents.length]),
                  const SizedBox(width: 8),
                  Expanded(child: Text("${e.key}")),
                  Text(_fmtNum(e.value)),
                ]),
              );
            }),
          ),
        ]),
      ),
    );
  }

  Widget buildSectionHorizontalChart() {
    final data = aggregate(KEY_SECTION);
    if (data.isEmpty) return buildEmptyCard("Section Wise Qty");

    final limited = topNMap(data, 20); // top 20 sections
    final items = limited.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = items.first.value;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Section vs GRAND TOTAL", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Column(
            children: List.generate(items.length, (i) {
              final e = items[i];
              final pct = (maxVal > 0) ? (e.value / maxVal) : 0.0;
              final barColor = Colors.blueAccent.shade700;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(e.key, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 6,
                      child: Stack(
                        children: [
                          Container(
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: pct.clamp(0.0, 1.0),
                            child: Container(
                              height: 28,
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(width: 70, child: Text(_fmtNum(e.value), textAlign: TextAlign.right)),
                  ],
                ),
              );
            }),
          ),
        ]),
      ),
    );
  }

  Widget buildEmptyCard(String title) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text("$title — No data available", style: const TextStyle(fontSize: 14)),
      ),
    );
  }

  String _fmtNum(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    if (error.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Parent Sheet Dashboard"), backgroundColor: Colors.deepPurple),
        body: Center(child: Text(error)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Parent Sheet Dashboard"), backgroundColor: Colors.deepPurple),
      body: loaded == false
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          buildMerchantBarChart(),
          buildFabricPieChart(),
          buildVendorPieChart(),
          buildSectionHorizontalChart(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
