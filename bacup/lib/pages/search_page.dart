import 'package:flutter/material.dart';
import '../services/excel_service.dart';

class SearchPage extends StatefulWidget {
  final ExcelService excelService;
  const SearchPage({super.key, required this.excelService});

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController controller = TextEditingController();
  String output = "";
  bool fileLoaded = false;
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Excel Smart Search")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload Excel File"),
              onPressed: () async {
                setState(() => loading = true);

                bool ok = await widget.excelService.pickExcel();

                setState(() {
                  loading = false;
                  fileLoaded = ok;

                  if (ok) {
                    output = "✔ Excel Loaded Successfully!";
                  } else {
                    output = "❌ ${widget.excelService.lastError}";
                  }
                });
              },
            ),

            const SizedBox(height: 12),

            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: "Type item or text",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    child: const Text("Search"),
                    onPressed: () {
                      if (!fileLoaded) {
                        setState(() => output = "❌ Please upload Excel first!");
                        return;
                      }

                      final res =
                      widget.excelService.search(controller.text.trim());
                      setState(() => output = res);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.clear();
                    setState(() => output = "");
                  },
                )
              ],
            ),

            const SizedBox(height: 12),

            if (loading) const LinearProgressIndicator(),

            const SizedBox(height: 8),

            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  output,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
