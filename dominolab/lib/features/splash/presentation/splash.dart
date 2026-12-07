import 'package:flutter/material.dart';
import '../../../core/theme/lab_theme.dart';
import '../../../core/widgets/domino_mark.dart';
import '../../gallery/presentation/home.dart';
class SplashScreen extends StatefulWidget {const SplashScreen({super.key});@override State<SplashScreen> createState()=>_SplashScreenState();}
class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
 late final AnimationController animation;
 @override void initState(){super.initState();animation=AnimationController(vsync:this,duration:const Duration(milliseconds:1350));WidgetsBinding.instance.addPostFrameCallback((_){if(!mounted)return;if(MediaQuery.of(context).disableAnimations){open();}else{animation.forward().then((_)=>open());}});}
 void open(){if(!mounted)return;Navigator.of(context).pushReplacement(PageRouteBuilder(pageBuilder:(_,__,___)=>const HomeScreen(),transitionDuration:const Duration(milliseconds:250),transitionsBuilder:(_,a,__,child)=>FadeTransition(opacity:a,child:child)));}
 @override void dispose(){animation.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[AnimatedBuilder(animation:animation,builder:(_,__)=>DominoMark(progress:animation.value)),const SizedBox(height:24),const Text('DominoLab',style:TextStyle(fontSize:40,fontWeight:FontWeight.w800,letterSpacing:-2)),const SizedBox(height:8),const Text('MAKE MOTION.',style:TextStyle(color:LabTheme.mint,letterSpacing:4,fontSize:12)),const SizedBox(height:40),SizedBox(width:100,child:AnimatedBuilder(animation:animation,builder:(_,__)=>LinearProgressIndicator(value:animation.value,minHeight:3)))]))));
}
