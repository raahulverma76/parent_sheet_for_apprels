import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';

class ExcelService {
  List<String> headers = [];
  List<List<String>> rows = [];
  String lastError = "";

  Future<bool> pickExcel() async {
    lastError = "";
    headers.clear();
    rows.clear();

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        withData: true,
      );

      if (result == null) {
        lastError = "No file selected.";
        return false;
      }

      Uint8List? bytes = result.files.single.bytes;
      if (bytes == null) {
        lastError = "Cannot read file bytes.";
        return false;
      }

      // Read Excel
      final excel = Excel.decodeBytes(bytes);

      final sheet = excel.tables.values.first;

      if (sheet.rows.isEmpty) {
        lastError = "Excel is empty.";
        return false;
      }

      // Header row
      headers = sheet.rows.first
          .map((cell) => (cell?.value.toString() ?? "").trim().toLowerCase())
          .toList();

      // Data rows
      for (int i = 1; i < sheet.rows.length; i++) {
        rows.add(
          sheet.rows[i]
              .map((cell) => (cell?.value.toString() ?? "").trim())
              .toList(),
        );
      }

      return true;

    } catch (e) {
      lastError = "Excel read error: $e";
      return false;
    }
  }

  // MULTI-KEYWORD SEARCH
  String search(String query) {
    if (rows.isEmpty) return "❌ Please upload Excel first.";

    // Split by comma → ["oj-1906-26", "fabric?", "akg?"]
    List<String> keywords = query
        .toLowerCase()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (keywords.isEmpty) return "❌ Please type something.";

    for (var row in rows) {
      bool allMatched = true;

      for (String key in keywords) {
        // keyword contains "?"
        if (key.endsWith("?")) {
          key = key.replaceAll("?", "").trim();
        }

        bool foundKey = false;

        for (var cell in row) {
          if (cell.toLowerCase().contains(key)) {
            foundKey = true;
            break;
          }
        }

        if (!foundKey) {
          allMatched = false;
          break;
        }
      }

      if (allMatched) {
        return formatRow(row);
      }
    }

    return "❌ No matching data found.";
  }

  // FORMAT OUTPUT
  String formatRow(List<String> row) {
    StringBuffer out = StringBuffer("✔ Match Found:\n\n");

    for (int i = 0; i < headers.length; i++) {
      String value = row[i].isEmpty ? "null" : row[i];
      out.writeln("${headers[i].toUpperCase()} : $value");
    }

    return out.toString();
  }
}
