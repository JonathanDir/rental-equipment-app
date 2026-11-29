import 'package:flutter/material.dart';

import 'screens/equipment_list_screen.dart';

void main() => runApp(const RentalOutdoorApp());

class RentalOutdoorApp extends StatelessWidget {
  const RentalOutdoorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF176B5B),
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: 'Rimba Rental',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        scaffoldBackgroundColor: scheme.surface,
        appBarTheme: const AppBarTheme(centerTitle: false),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(),
        ),
      ),
      home: const EquipmentListScreen(),
    );
  }
}
