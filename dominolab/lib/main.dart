import 'package:flutter/material.dart';
import 'presentation/home.dart';
void main() => runApp(const DominoLab());
class DominoLab extends StatelessWidget {
  const DominoLab({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'DominoLab',
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF36D9B6), brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xFF101820)),
    home: const HomeScreen(),
  );
}
