import 'package:flutter/material.dart';
import '../../domain/entities/scene.dart';
import '../../../challenges/domain/challenge.dart';
class BoardPainter extends CustomPainter {
  BoardPainter(this.scene,this.selected,this.preview,this.lineStart,[this.challenge]);
  final Challenge? challenge;
  final Scene scene; final String? selected; final Piece? preview; final Offset? lineStart;
  static double scale(Size s)=> (s.width/19<s.height/13?s.width/19:s.height/13);
  static Offset toWorld(Offset p,Size s)=>(p-Offset(s.width/2,s.height/2))/scale(s)+const Offset(0,-2);
  @override
  void paint(Canvas canvas,Size size){
    canvas.drawColor(const Color(0xFF131D18),BlendMode.src);canvas.save();canvas.translate(size.width/2,size.height/2);canvas.scale(scale(size));canvas.translate(0,2);
    final grid=Paint()..color=const Color(0xFF293B30)..strokeWidth=.025;
    for(double x=-9;x<=9;x+=.5)canvas.drawLine(Offset(x,-8),Offset(x,4),grid);
    for(double y=-8;y<=4;y+=.5)canvas.drawLine(Offset(-9,y),Offset(9,y),grid);
    final floorPaint=Paint()..color=const Color(0xFF546B58);
    if(challenge?.gap==true){canvas.drawRect(const Rect.fromLTRB(-9,4,-2,4.44),floorPaint);canvas.drawRect(const Rect.fromLTRB(2,4,9,4.44),floorPaint);}else{canvas.drawRect(const Rect.fromLTRB(-9,4,9,4.44),floorPaint);}
    if(challenge!=null)canvas.drawCircle(Offset(challenge!.x,challenge!.y),Challenge.radius,Paint()..color=const Color(0xFFFFD166));
    for(final p in scene.pieces)drawPiece(canvas,p,false);
    if(preview!=null)drawPiece(canvas,preview!,true);
    if(lineStart!=null)canvas.drawCircle(lineStart!, .2,Paint()..color=Colors.amber);
    canvas.restore();
  }
  void drawPiece(Canvas c,Piece p,bool ghost){c.save();c.translate(p.x,p.y);c.rotate(p.angle);final color=switch(p.type){'ball'=>const Color(0xFFFFBC66),'ramp'=>const Color(0xFF8798FF),'barrier'=>const Color(0xFFB0BEC5),_=>const Color(0xFFB9F36A)};final paint=Paint()..color=ghost?color.withAlpha(110):color;final rect=Rect.fromCenter(center:Offset.zero,width:p.width,height:p.height);if(p.type=='ball'){c.drawCircle(Offset.zero,p.width/2,paint);}else{c.drawRect(rect,paint);}if(p.id==selected&&!ghost)c.drawRect(rect.inflate(.08),Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=.06);c.restore();}
  @override bool shouldRepaint(covariant BoardPainter old)=>true;
}

