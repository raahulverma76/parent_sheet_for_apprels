import 'package:flutter/material.dart';
import 'sheet_diff_service.dart';

class SheetDiffPage extends StatefulWidget {
  const SheetDiffPage({super.key});

  @override
  State<SheetDiffPage> createState() => _SheetDiffPageState();
}

class _SheetDiffPageState extends State<SheetDiffPage> {
  final SheetDiffService diffService = SheetDiffService(headerRowNumber: 1);

  List<Map<String, dynamic>> changes = [];
  double matchPercent = 0.0;

  bool oldLoaded = false;
  bool newLoaded = false;

  String status = "Upload BOTH sheets to begin.";

  final TextEditingController filterCtrl = TextEditingController();

  Future<void> pickOld() async {
    bool ok = await diffService.pickOldSheet();
    setState(() {
      oldLoaded = ok;
      status = ok ? "OLD Sheet Uploaded ✔" : "OLD Upload Failed";
    });
  }

  Future<void> pickNew() async {
    bool ok = await diffService.pickNewSheet();
    setState(() {
      newLoaded = ok;
      status = ok ? "NEW Sheet Uploaded ✔" : "NEW Upload Failed";
    });
  }

  void compareNow() {
    if (!oldLoaded || !newLoaded) {
      setState(() => status = "Upload both sheets first!");
      return;
    }

    final r = diffService.compareSheets(filter: filterCtrl.text);

    setState(() {
      changes = r["changes"];
      matchPercent = r["matchPercent"];
      status = "Changes found: ${changes.length}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Excel Change Detector"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: pickOld,
                    child: const Text("Upload OLD"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: pickNew,
                    child: const Text("Upload NEW"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              "Match %: ${matchPercent.toStringAsFixed(2)}%",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: filterCtrl,
              decoration: const InputDecoration(
                labelText: "Filter whole row (e.g. boys)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              icon: const Icon(Icons.compare),
              label: const Text("Compare Now"),
              onPressed: compareNow,
            ),

            const SizedBox(height: 10),

            Text(status,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),

            const SizedBox(height: 10),

            Expanded(
              child: changes.isEmpty
                  ? Center(
                  child: Text("No changes found",
                      style: TextStyle(color: Colors.grey.shade600)))
                  : ListView.builder(
                itemCount: changes.length,
                itemBuilder: (context, i) {
                  final c = changes[i];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                          color: Colors.deepPurple, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("📍 Cell: ${c['cell']}",
                            style: const TextStyle(
                                fontSize: 17,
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
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
