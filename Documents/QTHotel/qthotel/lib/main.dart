import 'package:material_ui/material_ui.dart';

import 'dashboard_page.dart';

void main() {
  runApp(const QTHotelApp());
}

class QTHotelApp extends StatelessWidget {
  const QTHotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QTHotel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
      ),
      home: const DashboardPage(),
    );
  }
}
