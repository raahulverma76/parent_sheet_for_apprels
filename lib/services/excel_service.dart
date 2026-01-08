import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
//import 'package:syncfusion_flutter_core/core.dart';

Excel safeLoadExcel(Uint8List bytes) {
  return Excel.decodeBytes(bytes);
}



class ExcelService {
  List<String> headers = []; // original header strings (trimmed)
  List<List<String>> rows = [];
  String lastError = "";

  // Dynamic mappings (normalized header keys)
  Set<String> qtyColumnNormalized = {}; // user-declared qty headers
  String? styleColumnNormalized; // which header to prefer as style column (normalized)

  // ---------- helpers ----------
  String _normalize(String s) {
    return s
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _compact(String s) {
    return s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  // ---------- load Excel ----------
  Future<bool> pickExcel() async {
    lastError = "";
    headers.clear();
    rows.clear();
    qtyColumnNormalized.clear();
    styleColumnNormalized = null;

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

      final excel = safeLoadExcel(bytes)
      ;
      if (excel.tables.isEmpty) {
        lastError = "No sheets in Excel.";
        return false;
      }

      final sheet = excel.tables.values.first;
      if (sheet.rows.isEmpty) {
        lastError = "Excel is empty.";
        return false;
      }

      // read headers (keep original casing, but trimmed)
      headers = sheet.rows.first
          .map((c) => (c?.value.toString().trim() ?? ""))
          .toList();

      // rows: keep original cell strings
      for (int r = 1; r < sheet.rows.length; r++) {
        rows.add(sheet.rows[r]
            .map((c) => (c?.value.toString().trim() ?? ""))
            .toList());
      }

      return true;
    } catch (e) {
      lastError = "Excel read error: $e";
      return false;
    }
  }

  // ---------- header fuzzy finders ----------
  // find best header (original string) that matches token (user typed)
  String findHeaderByToken(String token) {
    if (token.trim().isEmpty) return "";

    final tnorm = _normalize(token);
    final tcompact = _compact(token);

    // exact normalized match first
    for (var h in headers) {
      if (_normalize(h) == tnorm) return h;
    }

    // contains normalized
    for (var h in headers) {
      if (_normalize(h).contains(tnorm)) return h;
    }

    // compact (digits/letters only) match
    for (var h in headers) {
      if (_compact(h).contains(tcompact) || tcompact.contains(_compact(h))) return h;
    }

    // fuzzy: words intersection
    final tokens = tnorm.split(' ');
    int bestScore = 0;
    String best = "";
    for (var h in headers) {
      final hn = _normalize(h);
      int score = 0;
      for (var tk in tokens) {
        if (tk.isEmpty) continue;
        if (hn.contains(tk)) score++;
      }
      if (score > bestScore) {
        bestScore = score;
        best = h;
      }
    }
    if (bestScore > 0) return best;

    return "";
  }

  // ---------- mappings setters ----------
  List<String> setQtyColumnsFromList(List<String> userNames) {
    final mapped = <String>[];
    for (var name in userNames) {
      final h = findHeaderByToken(name);
      if (h.isNotEmpty) {
        qtyColumnNormalized.add(_normalize(h));
        mapped.add(h);
      }
    }
    return mapped;
  }

  String? setStyleColumn(String userName) {
    final h = findHeaderByToken(userName);
    if (h.isEmpty) return null;
    styleColumnNormalized = _normalize(h);
    return h;
  }

  void clearMappings() {
    qtyColumnNormalized.clear();
    styleColumnNormalized = null;
  }

  Map<String, dynamic> showMappings() {
    final map = <String, dynamic>{};
    map['qty'] = qtyColumnNormalized.toList();
    map['style'] = styleColumnNormalized;
    return map;
  }

  // ---------- row matching (search query) ----------
  List<int> findMatchingRows(String query) {
    final q = _compact(query.toLowerCase());
    if (q.isEmpty) return [];

    final matches = <int>[];
    for (int r = 0; r < rows.length; r++) {
      bool matched = false;
      for (var cell in rows[r]) {
        final c = _compact(cell.toLowerCase());
        if (c.contains(q)) {
          matched = true;
          break;
        }
      }
      if (matched) matches.add(r);
    }
    return matches;
  }

  bool _isQtyHeaderAuto(String header) {
    final hn = _normalize(header);
    return hn.contains('qty') ||
        hn.contains('quantity') ||
        hn.contains('pcs') ||
        hn.contains('stock') ||
        hn.contains('total') ||
        hn.contains('grand') ||
        hn.contains('balance');
  }

  int headerIndexOf(String headerOriginal) {
    for (int i = 0; i < headers.length; i++) {
      if (headers[i] == headerOriginal) return i;
    }
    return -1;
  }

  String getCell(int rowIndex, String headerOriginal) {
    final idx = headerIndexOf(headerOriginal);
    if (idx == -1) return "";
    if (rowIndex < 0 || rowIndex >= rows.length) return "";
    final row = rows[rowIndex];
    if (idx >= row.length) return "";
    return row[idx];
  }

  bool isHeaderQty(String headerOriginal) {
    final norm = _normalize(headerOriginal);
    if (qtyColumnNormalized.isNotEmpty) {
      return qtyColumnNormalized.contains(norm);
    } else {
      return _isQtyHeaderAuto(headerOriginal);
    }
  }

  Map<String, dynamic> buildSummedResult(List<int> matchedRows, List<String> selectedHeadersOriginal) {
    final result = <String, dynamic>{};

    for (var header in selectedHeadersOriginal) {
      if (isHeaderQty(header)) {
        double sum = 0.0;
        for (var r in matchedRows) {
          final raw = getCell(r, header).replaceAll(',', '').trim();
          final n = double.tryParse(raw);
          if (n != null) sum += n;
        }
        result[header] = sum;
      } else {
        final set = <String>{};
        for (var r in matchedRows) {
          final v = getCell(r, header).trim();
          if (v.isNotEmpty) set.add(v);
        }
        if (set.isEmpty) {
          result[header] = "Not available";
        } else if (set.length == 1) {
          result[header] = set.first;
        } else {
          result[header] = set.join(", ");
        }
      }
    }

    return result;
  }

  List<String> listAllHeaders() => List.from(headers);
}
