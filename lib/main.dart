import 'package:flutter/material.dart';
import 'package:parent_sheet/pages/home_page.dart';
import 'package:parent_sheet/pages/search_page.dart';
import 'package:parent_sheet/sheetchecker/sheet_checker_page.dart';
import 'package:parent_sheet/sheetchecker/sheet_diff_page.dart';
import 'package:parent_sheet/calculators/calculators_page.dart';
import 'package:parent_sheet/pages/upload_page.dart';
import 'package:parent_sheet/pages/charts_dashboard_page.dart';
import 'package:parent_sheet/services/excel_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Parent Sheet',
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),

        // Old tools
        '/excelReader': (context) => SearchPage(excelService: ExcelService()),
        '/sheetChecker': (context) => const SheetCheckerPage(),
        '/sheetDiff': (context) => const SheetDiffPage(),
        //'/calculators': (context) => const CalculatorsPage(),

        // NEW
        '/uploadPage': (context) => const UploadPage(),
        '/chartsDashboard': (context) => const ChartsDashboardPage(),
      },
    );
  }
}
