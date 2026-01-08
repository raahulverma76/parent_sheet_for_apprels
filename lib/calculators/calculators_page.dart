// import 'package:flutter/material.dart';
// import 'package:parent_sheet/calculators/calculators_all.dart';
//
// class CalculatorsPage extends StatelessWidget {
//   const CalculatorsPage({super.key});
//
//   static const List<String> calculators = [
//     "1. SAM / SMV Calculator",
//     "2. Line Efficiency Calculator",
//     "3. Operator Efficiency Calculator",
//     "4. Production Capacity Calculator",
//     "5. Machine Requirement Calculator",
//     "6. Takt Time Calculator",
//     "7. Minutes Produced per Operator (MPO) Calculator",
//     "8. Productivity Calculator",
//     "9. WIP (Work In Progress) Calculator",
//     "10. Cutting Capacity Calculator",
//     "11. Fabric Consumption Calculator",
//     "12. Marker Efficiency Calculator",
//     "13. Fabric Cost Calculator",
//     "14. Garment Costing Calculator",
//     "15. Overhead Cost Calculator",
//     "16. Trims Cost Calculator",
//     "17. Wastage Calculator",
//     "18. Rejection % Calculator",
//     "19. DHU (Defects per Hundred Units) Calculator",
//     "20. Quality Score Calculator",
//     "21. Packing Productivity Calculator",
//     "22. Finishing Output Calculator",
//     "23. IE Manpower Planning Calculator",
//     "24. Daily Production Report Calculator",
//     "25. Stock & Inventory Aging Calculator",
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Industry Calculators"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             const Text(
//               "Select a calculator (names only). Tap to open placeholder.",
//               style: TextStyle(fontSize: 16),
//             ),
//             const SizedBox(height: 12),
//             Expanded(
//               child: ListView.separated(
//                 itemCount: calculators.length,
//                 separatorBuilder: (_, __) => const Divider(height: 1),
//                 itemBuilder: (context, index) {
//                   final title = calculators[index];
//                   return ListTile(
//                     contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//                     title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
//                     trailing: const Icon(Icons.chevron_right),
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => CalculatorDetailPage(
//                             index: index + 1,
//                             title: title,
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
