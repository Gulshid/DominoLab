import 'package:flutter/material.dart';
import 'dart:math' as math;
class Victory extends StatelessWidget {
  const Victory({super.key});
  @override Widget build(BuildContext context)=>TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:1100),builder:(context,t,child)=>CustomPaint(foregroundPainter:_Sparkles(t),child:child),child:const Card(child:Padding(padding:EdgeInsets.all(14),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.emoji_events,color:Colors.amber),SizedBox(width:8),Text('Challenge complete!',style:TextStyle(fontWeight:FontWeight.bold))]))));
}
class _Sparkles extends CustomPainter {
  _Sparkles(this.t);final double t;
  @override void paint(Canvas c,Size s){for(var i=0;i<20;i++){final a=i*math.pi/10;final p=Offset(s.width/2+math.cos(a)*t*s.width*.45,s.height/2+math.sin(a)*t*30);c.drawCircle(p,3,Paint()..color=Colors.amber.withAlpha(((1-t)*255).round()));}}
  @override bool shouldRepaint(covariant _Sparkles old)=>old.t!=t;
}
