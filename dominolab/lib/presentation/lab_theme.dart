import 'package:flutter/material.dart';

class LabTheme {
  static const mint = Color(0xFF36D9B6);
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(seedColor: mint, brightness: Brightness.dark).copyWith(primary: mint, surface: const Color(0xFF192630));
    return ThemeData(useMaterial3: true, colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF101820),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF101820), centerTitle: false),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(48,48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
      inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
      navigationBarTheme: const NavigationBarThemeData(backgroundColor: Color(0xFF192630)));
  }
}
