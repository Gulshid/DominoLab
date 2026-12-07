import 'package:flutter/material.dart';
import 'core/theme/lab_theme.dart';
import 'features/splash/presentation/splash.dart';
void main()=>runApp(const DominoLab());
class DominoLab extends StatelessWidget {const DominoLab({super.key});@override Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,title:'DominoLab',theme:LabTheme.dark(),home:const SplashScreen());}
