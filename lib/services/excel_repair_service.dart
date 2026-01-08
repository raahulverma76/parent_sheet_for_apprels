import 'dart:typed_data';
import 'package:excel/excel.dart';

/// SIMPLE & UNIVERSAL EXCEL LOADER
/// Loads any .xls / .xlsx without modifying data.
/// If file is corrupted → returns an empty Excel sheet (safe fallback).
class ExcelRepairService {

  static Future<Excel?> loadSafe(Uint8List bytes) async {

    // 1) Normal load (no cleaning, no changes)
    try {
      final excel = Excel.decodeBytes(bytes);
      return excel; // Working return
    } catch (e) {
      print("Normal load failed: $e");
    }

    // 2) Fallback -> return a simple empty sheet
    try {
      final excel = Excel.createExcel();
      final sheet = excel.sheets.values.first;
      [TextCellValue("EXCEL CORRUPT — FAILED TO LOAD")];
      return excel;
    } catch (e) {
      print("Fallback failed: $e");
    }

    return null;
  }
}
