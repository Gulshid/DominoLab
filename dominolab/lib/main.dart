import 'package:flutter/material.dart';
import 'presentation/home.dart';
import 'presentation/lab_theme.dart';
void main() => runApp(const DominoLab());
class DominoLab extends StatelessWidget {
  const DominoLab({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'DominoLab',
    theme: LabTheme.dark(),
    home: const HomeScreen(),
  );
}
