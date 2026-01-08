import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

class SheetDiffService {
  List<String> headers = [];
  List<List<String>> oldRows = [];
  List<List<String>> newRows = [];

  final int headerRowNumber;
  SheetDiffService({this.headerRowNumber = 1});

  // Convert column index → Excel Letter (C52 etc)
  String _colLetter(int index) {
    int n = index;
    String s = "";
    while (n >= 0) {
      s = String.fromCharCode((n % 26) + 65) + s;
      n = (n ~/ 26) - 1;
    }
    return s;
  }

  // Parse excel bytes into rows
  List<List<String>> _parseSheet(Uint8List bytes) {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables.values.first;

    headers = sheet.rows.first
        .map((c) => (c?.value?.toString() ?? "").trim())
        .toList();

    List<List<String>> rows = [];
    for (int r = 1; r < sheet.rows.length; r++) {
      rows.add(sheet.rows[r]
          .map((c) => (c?.value?.toString() ?? "").trim())
          .toList());
    }
    return rows;
  }

  Future<bool> pickOldSheet() async {
    final res = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ["xlsx"],
    );
    if (res == null) return false;
    oldRows = _parseSheet(res.files.single.bytes!);
    return true;
  }

  Future<bool> pickNewSheet() async {
    final res = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ["xlsx"],
    );
    if (res == null) return false;
    newRows = _parseSheet(res.files.single.bytes!);
    return true;
  }

  // Compare both sheets
  Map<String, dynamic> compareSheets({String filter = ""}) {
    filter = filter.toLowerCase().trim();

    List<Map<String, dynamic>> changes = [];

    int sameCells = 0;
    int totalCellsOld = oldRows.fold(0, (a, r) => a + r.length);
    int totalCellsNew = newRows.fold(0, (a, r) => a + r.length);
    int totalCompared =
    totalCellsOld < totalCellsNew ? totalCellsOld : totalCellsNew;

    int minRows =
    oldRows.length < newRows.length ? oldRows.length : newRows.length;

    for (int r = 0; r < minRows; r++) {
      var oldRow = oldRows[r];
      var newRow = newRows[r];

      String combinedRow =
      ([...oldRow, ...newRow]).join(" ").toLowerCase();

      bool showRow = filter.isEmpty || combinedRow.contains(filter);

      int maxCols =
      oldRow.length > newRow.length ? oldRow.length : newRow.length;

      for (int c = 0; c < maxCols; c++) {
        String oldVal = c < oldRow.length ? oldRow[c] : "";
        String newVal = c < newRow.length ? newRow[c] : "";

        if (oldVal == newVal) sameCells++;

        if (!showRow) continue;

        if (oldVal != newVal) {
          String colLetter = _colLetter(c);
          int excelRow = headerRowNumber + r + 1;

          changes.add({
            "type": "modified",
            "column": c < headers.length ? headers[c] : "Column ${c + 1}",
            "cell": "$colLetter$excelRow",
            "oldValue": oldVal,
            "newValue": newVal,
          });
        }
      }
    }

    double matchPercent =
    totalCompared == 0 ? 0 : (sameCells / totalCompared) * 100;

    return {
      "changes": changes,
      "matchPercent": matchPercent,
      "totalCellsOld": totalCellsOld,
      "totalCellsNew": totalCellsNew,
      "totalCompared": totalCompared,
      "sameCells": sameCells,
    };
  }
}
