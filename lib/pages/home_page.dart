import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Parent Sheet Tools",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // ---------------------------
            //  TOP MENU ICONS ROW
            // ---------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _menuIcon(
                  icon: Icons.table_chart,
                  label: "Read",
                  onTap: () => Navigator.pushNamed(context, '/excelReader'),
                ),

                _menuIcon(
                  icon: Icons.compare_arrows,
                  label: "Compare",
                  onTap: () => Navigator.pushNamed(context, '/sheetChecker'),
                ),

                _menuIcon(
                  icon: Icons.calculate,
                  label: "Tools",
                  onTap: () => Navigator.pushNamed(context, '/calculators'),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // ---------------------------
            // MAIN CENTER TEXT
            // ---------------------------

            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 80),

                /// ---- OUTLINED CIRCLE BUTTON ----
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/uploadPage');
                  },
                  child: Container(
                    height: 150,
                    width: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.deepPurple,
                        width: 8,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.upload_file, size: 38, color: Colors.deepPurple),
                        SizedBox(height: 8),
                        Text(
                          "Upload\nSheet",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.deepPurple,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  "Welcome to Parent Sheet Tools",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),

              ],
        ),
      ),
    );
  }

  // ---------------------------
  //  ICON BUTTON WIDGET
  // ---------------------------
  Widget _menuIcon({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Colors.deepPurple,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
