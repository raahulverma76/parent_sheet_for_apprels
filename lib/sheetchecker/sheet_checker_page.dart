import 'package:flutter/material.dart';
import 'sheet_diff_service.dart';

class SheetCheckerPage extends StatefulWidget {
  const SheetCheckerPage({super.key});

  @override
  State<SheetCheckerPage> createState() => _SheetCheckerPageState();
}

class _SheetCheckerPageState extends State<SheetCheckerPage> {
  final SheetDiffService service = SheetDiffService(headerRowNumber: 1);

  String status = "Upload OLD and NEW sheets to compare";
  bool oldLoaded = false;
  bool newLoaded = false;
  bool loading = false;

  double matchPercent = 0.0;
  int totalCellsOld = 0;
  int totalCellsNew = 0;
  int totalCompared = 0;
  int sameCells = 0;

  List<Map<String, dynamic>> changes = [];

  final TextEditingController filterCtrl = TextEditingController();

  // --------------------------
  // PICK OLD
  // --------------------------
  Future<void> pickOld() async {
    setState(() {
      loading = true;
      status = "Loading OLD sheet...";
    });

    final ok = await service.pickOldSheet();

    setState(() {
      loading = false;
      oldLoaded = ok;
      status = ok ? "OLD sheet loaded ✔" : "Failed to load OLD sheet ❌";
    });

    if (ok) _refreshMatchInfo();
  }

  // --------------------------
  // PICK NEW
  // --------------------------
  Future<void> pickNew() async {
    setState(() {
      loading = true;
      status = "Loading NEW sheet...";
    });

    final ok = await service.pickNewSheet();

    setState(() {
      loading = false;
      newLoaded = ok;
      status = ok ? "NEW sheet loaded ✔" : "Failed to load NEW sheet ❌";
    });

    if (ok) _refreshMatchInfo();
  }

  // --------------------------
  // UPDATE MATCH %
  // --------------------------
  void _refreshMatchInfo() {
    if (!oldLoaded || !newLoaded) return;

    final r = service.compareSheets(filter: "");

    matchPercent = (r["matchPercent"] as double?) ?? 0.0;
    totalCellsOld = (r["totalCellsOld"] as int?) ?? 0;
    totalCellsNew = (r["totalCellsNew"] as int?) ?? 0;
    totalCompared = (r["totalCompared"] as int?) ?? 0;
    sameCells = (r["sameCells"] as int?) ?? 0;

    setState(() {});
  }

  // --------------------------
  // COMPARE NOW
  // --------------------------
  void _compareNow() {
    if (!oldLoaded || !newLoaded) {
      setState(() => status = "Please upload BOTH sheets first.");
      return;
    }

    setState(() {
      loading = true;
      status = "Comparing sheets...";
      changes = [];
    });

    final result = service.compareSheets(filter: filterCtrl.text.trim());

    setState(() {
      changes = result["changes"].cast<Map<String, dynamic>>();
      matchPercent = (result["matchPercent"] as double?) ?? 0.0;
      totalCellsOld = (result["totalCellsOld"] as int?) ?? 0;
      totalCellsNew = (result["totalCellsNew"] as int?) ?? 0;
      totalCompared = (result["totalCompared"] as int?) ?? 0;
      sameCells = (result["sameCells"] as int?) ?? 0;
      loading = false;
      status =
      "Found ${changes.length} changes — Match ${matchPercent.toStringAsFixed(2)}%";
    });
  }

  // --------------------------
  // SMALL BADGE
  // --------------------------
  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }

  // --------------------------
  // UI BUILD
  // --------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Excel Change Detector"),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Upload Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: pickOld,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                    child: const Text("Upload OLD Sheet"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: pickNew,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                    child: const Text("Upload NEW Sheet"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Sheet Info Row
            Row(
              children: [
                _badge(oldLoaded ? "OLD Loaded ✔" : "OLD Missing ✕",
                    oldLoaded ? Colors.green : Colors.grey),
                const SizedBox(width: 10),
                _badge(newLoaded ? "NEW Loaded ✔" : "NEW Missing ✕",
                    newLoaded ? Colors.green : Colors.grey),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              "Match %: ${matchPercent.toStringAsFixed(2)}% | Compared: $totalCompared | Same: $sameCells",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 12),

            // Filter + Compare
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: filterCtrl,
                    decoration: const InputDecoration(
                      labelText: "Filter whole row (e.g. boys, men, fabric)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _compareNow,
                  icon: const Icon(Icons.compare),
                  label: const Text("Compare"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Status + Loader
            Row(
              children: [
                _badge(status, Colors.deepPurple),
                const SizedBox(width: 12),
                if (loading) const CircularProgressIndicator(),
              ],
            ),

            const SizedBox(height: 12),

            // Results List
            Expanded(
              child: changes.isEmpty
                  ? Center(
                child: Text(
                  "No changes to show",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              )
                  : ListView.builder(
                  itemCount: changes.length,
                  itemBuilder: (context, i) {
                    final c = changes[i];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.deepPurple, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("📍 Cell: ${c['cell']}",
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),

                          const SizedBox(height: 6),

                          Text("🔠 Column: ${c['column']}"),

                          const SizedBox(height: 6),

                          Row(
                            children: [
                              const Text("❌ OLD: ",
                                  style: TextStyle(color: Colors.red)),
                              Expanded(child: Text(c["oldValue"])),
                            ],
                          ),

                          Row(
                            children: [
                              const Text("✅ NEW: ",
                                  style: TextStyle(color: Colors.green)),
                              Expanded(child: Text(c["newValue"])),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
            ),
          ],
        ),
      ),
    );
  }
}
