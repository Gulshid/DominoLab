import 'package:flutter/material.dart';
class LabTheme {
 static const mint=Color(0xFFB9F36A), bg=Color(0xFF101411), panel=Color(0xFF1C241E), border=Color(0xFF344238), muted=Color(0xFFA2B3A5), board=Color(0xFF131D18);
 static ThemeData dark(){
 final scheme=ColorScheme.fromSeed(seedColor:mint,brightness:Brightness.dark).copyWith(primary:mint,onPrimary:bg,surface:panel,onSurface:const Color(0xFFF1F5EF),outline:border);
 return ThemeData(useMaterial3:true,colorScheme:scheme,scaffoldBackgroundColor:bg,appBarTheme:const AppBarTheme(backgroundColor:bg,surfaceTintColor:Colors.transparent,centerTitle:false),
 filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(48,52),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),
 inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:panel,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:const BorderSide(color:border))),
 navigationBarTheme:const NavigationBarThemeData(backgroundColor:panel,indicatorColor:Color(0xFF35482B),height:72),
 dividerColor:border, splashFactory:InkRipple.splashFactory);
 }
}
