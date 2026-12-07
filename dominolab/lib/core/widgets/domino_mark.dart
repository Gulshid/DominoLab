import 'package:flutter/material.dart';
import '../theme/lab_theme.dart';
class DominoMark extends StatelessWidget {
 const DominoMark({super.key,this.progress=1}); final double progress;
 @override Widget build(BuildContext context)=>CustomPaint(painter:_MarkPainter(progress),size:const Size(180,120));
}
class _MarkPainter extends CustomPainter {
 _MarkPainter(this.progress);final double progress;
 @override void paint(Canvas canvas,Size size){canvas.save();canvas.scale(size.width/180,size.height/120);
 final colors=[LabTheme.mint,const Color(0xFF6BDAC5),const Color(0xFFFFC174)];
 for(int i=0;i<3;i++){final t=(progress*1.5-i*.18).clamp(0.0,1.0).toDouble();canvas.save();canvas.translate(35+i*44,101);canvas.rotate(-.08+t*(.15+i*.30)); final r=RRect.fromRectAndRadius(const Rect.fromLTWH(-14,-78,28,78),const Radius.circular(7));canvas.drawRRect(r.shift(const Offset(3,3)),Paint()..color=Colors.black38);canvas.drawRRect(r,Paint()..color=colors[i]);final p=Paint()..color=LabTheme.bg;canvas.drawLine(const Offset(-10,-39),const Offset(10,-39),p..strokeWidth=1.5);for(final o in [const Offset(-5,-64),const Offset(5,-53),const Offset(0,-20)]){canvas.drawCircle(o,2.5,p);}canvas.restore();}
 canvas.drawLine(const Offset(10,104),const Offset(172,104),Paint()..color=LabTheme.muted.withAlpha(100)..strokeWidth=1);canvas.restore();}
 @override bool shouldRepaint(covariant _MarkPainter oldDelegate)=>oldDelegate.progress!=progress;
}
