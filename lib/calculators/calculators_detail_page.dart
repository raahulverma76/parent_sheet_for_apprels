import 'package:flutter/material.dart';

class CalculatorDetailPage extends StatelessWidget {
  final int index;
  final String title;

  const CalculatorDetailPage({super.key, required this.index, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title.replaceFirst(RegExp(r'^\d+\.\s*'), '')), // remove leading number
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text(
              "This is a placeholder page for the selected calculator. "
                  "You can add inputs, formulas and output here for the specific calculator.",
            ),
            const SizedBox(height: 20),
            // Example placeholder content — replace with real form widgets later
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: const [
                    Text("Inputs area"),
                    SizedBox(height: 10),
                    Text("Result area"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Back"),
            )
          ],
        ),
      ),
    );
  }
}
