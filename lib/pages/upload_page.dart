import 'dart:typed_data';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:parent_sheet/services/excel_repair_service.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xls', 'xlsx'],
      withData: true,
    );

    if (result == null) return;

    Uint8List fileBytes;

    // ----- FIX FOR ANDROID + iOS LARGE FILES -----
    if (result.files.first.bytes != null) {
      fileBytes = result.files.first.bytes!;
    } else {
      final path = result.files.first.path;
      if (path == null) return;
      fileBytes = await File(path).readAsBytes();
    }

    // Decode Excel File
    Excel excel;
    try {
      excel = await ExcelRepairService.loadSafe(fileBytes) ?? Excel.createExcel();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Invalid Excel File")),
      );
      return;
    }

    // List sheet names
    List<String> sheetNames = excel.tables.keys.toList();
    if (sheetNames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No sheets found!")),
      );
      return;
    }

    // ---- Ask user to choose sheet ----
    String? selectedSheet = await showDialog(
      context: context,
      builder: (_) {
        String temp = sheetNames.first;

        return AlertDialog(
          title: const Text("Select Sheet"),
          content: StatefulBuilder(
            builder: (context, setStateSB) {
              return DropdownButton<String>(
                isExpanded: true,
                value: temp,
                items: sheetNames
                    .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e),
                ))
                    .toList(),
                onChanged: (v) {
                  temp = v!;
                  setStateSB(() {});
                },
              );
            },
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, temp),
                child: const Text("OK")),
          ],
        );
      },
    );

    if (selectedSheet == null) return;

    // ---- Navigate to Dashboard ----
    Navigator.pushNamed(
      context,
      '/chartsDashboard',
      arguments: {
        'excel': excel,          // ← repaired excel object
        'sheet': selectedSheet,
      },
    );

  }

  Widget bigOutlinedCircleUploadButton() {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: BoxBorder.all(color: Colors.deepPurple, width: 4),
      ),
      child: const Center(
        child: Text(
          "Upload\nSheet",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload Parent Sheet"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Center(
        child: GestureDetector(
          onTap: pickFile,
          child: bigOutlinedCircleUploadButton(),
        ),
      ),
    );
  }
}
