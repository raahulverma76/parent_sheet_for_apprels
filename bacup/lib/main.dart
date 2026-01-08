import 'package:flutter/material.dart';
import 'pages/search_page.dart';
import 'services/excel_service.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final ExcelService excelService = ExcelService();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SearchPage(excelService: excelService),
    );
  }
}
