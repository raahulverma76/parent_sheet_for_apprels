import 'package:flutter/material.dart';
import '../services/excel_service.dart';

class SearchPage extends StatefulWidget {
  final ExcelService excelService;
  const SearchPage({super.key, required this.excelService});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController mainCtrl = TextEditingController();
  final TextEditingController headerSearchCtrl = TextEditingController();

  List<String> allHeaders = [];
  List<String> filteredHeaders = [];
  List<String> selectedHeaders = [];

  String output = "";
  bool loading = false;

  @override
  void initState() {
    super.initState();
    headerSearchCtrl.addListener(_filterHeaders);
  }

  void _filterHeaders() {
    final q = headerSearchCtrl.text.toLowerCase().trim();
    if (q.isEmpty) {
      filteredHeaders = List.from(allHeaders);
    } else {
      filteredHeaders =
          allHeaders.where((h) => h.toLowerCase().contains(q)).toList();
    }
    setState(() {});
  }

  Future<void> _loadExcel() async {
    setState(() => loading = true);
    final ok = await widget.excelService.pickExcel();
    setState(() => loading = false);

    if (!ok) {
      setState(() => output = widget.excelService.lastError);
      return;
    }

    allHeaders = widget.excelService.listAllHeaders();
    filteredHeaders = List.from(allHeaders);
    selectedHeaders.clear();
    output = "Excel loaded. You can now search.";
    setState(() {});
  }

  // COMMAND HANDLER (set qty: , set style: , etc.)
  void _handleMainInputCommand(String text) {
    final t = text.trim();
    if (t.isEmpty) return;

    final lower = t.toLowerCase();

    // SET QTY
    if (lower.startsWith("set qty:") || lower.startsWith("setqty:")) {
      final after = t.split(":").sublist(1).join(":").trim();
      final parts = after
          .split(RegExp(r'[,\n]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final mapped = widget.excelService.setQtyColumnsFromList(parts);
      if (mapped.isEmpty) {
        setState(() => output = "No matching qty headers found.");
      } else {
        setState(() => output = "Mapped qty columns: ${mapped.join(', ')}");
      }
      return;
    }

    // SET STYLE
    if (lower.startsWith("set style:") || lower.startsWith("setstyle:")) {
      final after = t.split(":").sublist(1).join(":").trim();
      final mapped = widget.excelService.setStyleColumn(after);

      if (mapped == null) {
        setState(() => output = "No matching style column found.");
      } else {
        setState(() => output = "Style column set to: $mapped");
      }
      return;
    }

    // SHOW MAPPINGS
    if (lower == "show mappings") {
      final m = widget.excelService.showMappings();
      setState(() =>
      output = "Mappings:\nqty: ${m['qty']}\nstyle: ${m['style']}");
      return;
    }

    // CLEAR
    if (lower == "clear mappings") {
      widget.excelService.clearMappings();
      setState(() => output = "Mappings cleared.");
      return;
    }
  }

  // ⭐ MAIN SEARCH FUNCTION ⭐
  void _runSearch() {
    final q = mainCtrl.text.trim();
    if (q.isEmpty) {
      setState(() => output = "Type something to search.");
      return;
    }

    // Execute command if typed (set qty, etc.)
    _handleMainInputCommand(q);

    // Prevent search if it was a command
    final lower = q.toLowerCase();
    if (lower.startsWith("set qty") ||
        lower.startsWith("set style") ||
        lower == "show mappings" ||
        lower == "clear mappings") {
      return;
    }

    final matched = widget.excelService.findMatchingRows(q);
    if (matched.isEmpty) {
      setState(() => output = "No matching rows found for '$q'.");
      return;
    }

    if (selectedHeaders.isEmpty) {
      setState(() =>
      output = "Select columns to show (use chips below search).");
      return;
    }

    // Build result data
    final res =
    widget.excelService.buildSummedResult(matched, selectedHeaders);

    final sb = StringBuffer();

    // HEADER
    sb.writeln("🔍 Smart Summary – Excel AI Result\n");

    // HUMAN SUMMARY
    sb.writeln("I checked all rows related to “$q”.\n");

    // MATCH COUNT
    sb.writeln("✔ Total matched rows: ${matched.length}\n");

    // DETAILS (dynamically from Excel)
    res.forEach((k, v) {
      sb.writeln("✔ ${k.toUpperCase()}: $v");
    });

    // FOOTER
    sb.writeln(
        "\nBased on your Excel data, this is the combined result for “$q”.\n");

    setState(() => output = sb.toString());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Universal Excel AI — Command Mode"),
          actions: [
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: _loadExcel,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // INPUT BOX
              TextField(
                controller: mainCtrl,
                decoration: const InputDecoration(
                  labelText:
                  "Type command or question (e.g. '610510 qty' or 'set qty: grand total')",
                  border: OutlineInputBorder(),
                ),
                onSubmitted: _handleMainInputCommand,
              ),

              const SizedBox(height: 8),

              // HEADER SEARCH BOX
              TextField(
                controller: headerSearchCtrl,
                decoration: const InputDecoration(
                  labelText: "Search columns (filter chips below)",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 8),

              // COLUMN CHIPS
              SizedBox(
                height: 85,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: filteredHeaders.map((h) {
                      final sel = selectedHeaders.contains(h);
                      return Padding(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 6),
                        child: ChoiceChip(
                          label: Text(h.toUpperCase()),
                          selected: sel,
                          onSelected: (_) {
                            setState(() {
                              if (sel) {
                                selectedHeaders.remove(h);
                              } else {
                                selectedHeaders.add(h);
                              }
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // BUTTONS
              Row(
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.search),
                    label: const Text("Search"),
                    onPressed: _runSearch,
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.info_outline),
                    label: const Text("Show Mappings"),
                    onPressed: () {
                      final m = widget.excelService.showMappings();
                      setState(() => output =
                      "Mappings:\nqty: ${m['qty']}\nstyle: ${m['style']}");
                    },
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // OUTPUT BOX
              Expanded(
                child: SingleChildScrollView(
                  child: output.isEmpty
                      ? Container()
                      : Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.deepPurple.shade100,
                          width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        )
                      ],
                    ),
                    child: Text(
                      output,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
