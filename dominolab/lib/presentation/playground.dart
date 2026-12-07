import 'package:flame/game.dart' hide Matrix4;
import 'package:flutter/material.dart';
import '../domain/scene.dart';
import '../domain/editor.dart';
import '../game/domino_game.dart';

class Playground extends StatefulWidget {
  const Playground({super.key, required this.scene});
  final Scene scene;
  @override
  State<Playground> createState() => _PlaygroundState();
}
class _PlaygroundState extends State<Playground> {
  late final SceneEditor editor = SceneEditor(widget.scene);
  DominoGame? game;
  bool get inPlay => game != null;
  bool paused = false;
  int revision = 0;
  String tool = 'domino';
  final transform = TransformationController();
  Offset? pointer, lineStart;
  @override
  void dispose(){transform.dispose();super.dispose();}
  void play(){setState((){game=DominoGame(editor.scene)..setPlaying(true);paused=false;revision++;});}
  void edit(){setState((){game?.setPlaying(false);game=null;paused=false;});}
  void reset(){if(inPlay)play();else setState((){pointer=null;lineStart=null;transform.value=Matrix4.identity();});}
  void tap(Offset local,Size size){
    final p=BoardPainter.toWorld(local,size);
    setState((){
      if(tool=='select')editor.selectAt(p.dx,p.dy);
      else if(tool=='line') {if(lineStart==null){lineStart=p;}else{editor.line(lineStart!.dx,lineStart!.dy,p.dx);lineStart=null;}}
      else if(tool!='pan')editor.add(tool,p.dx,p.dy);
      pointer=null;
    });
  }
  Widget action(String label,IconData icon,VoidCallback? callback)=>IconButton(tooltip:label,onPressed:callback,icon:Icon(icon));
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(editor.scene.name),actions:[action('Reset',Icons.restart_alt,reset)]),
    body:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Wrap(spacing:8,runSpacing:4,children:[FilledButton.icon(onPressed:inPlay?edit:null,icon:const Icon(Icons.edit),label:const Text('Edit')),FilledButton.icon(onPressed:inPlay?null:play,icon:const Icon(Icons.play_arrow),label:const Text('Start')),if(inPlay) OutlinedButton.icon(onPressed:()=>setState((){paused=!paused;game!.setPlaying(!paused);}),icon:Icon(paused?Icons.play_arrow:Icons.pause),label:Text(paused?'Resume':'Pause'))]),
      const SizedBox(height:8),Text(inPlay?(paused?'Paused · resume to continue':'Tap any domino or ball to trigger motion. Reset to replay.'):tool=='line'?'Tap the first and last positions for a horizontal row.':tool=='pan'?'Drag to pan, pinch to zoom.':'Choose a tool, then tap the grid. Drag briefly to preview placement.'),
      const SizedBox(height:8),
      Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(16),child:inPlay?GameWidget(key:ValueKey(revision),game:game!):LayoutBuilder(builder:(context,box){final size=Size(box.maxWidth,box.maxHeight);return InteractiveViewer(transformationController:transform,panEnabled:tool=='pan',scaleEnabled:tool=='pan',minScale:.5,maxScale:4,boundaryMargin:const EdgeInsets.all(200),child:GestureDetector(behavior:HitTestBehavior.opaque,onTapUp:tool=='pan'?null:(d)=>tap(d.localPosition,size),onPanStart:tool=='pan'||tool=='select'||tool=='line'?null:(d)=>setState(()=>pointer=BoardPainter.toWorld(d.localPosition,size)),onPanUpdate:tool=='pan'||tool=='select'||tool=='line'?null:(d)=>setState(()=>pointer=BoardPainter.toWorld(d.localPosition,size)),onPanEnd:tool=='pan'||tool=='select'||tool=='line'?null:(_){final p=pointer;if(p!=null)setState((){editor.add(tool,p.dx,p.dy);pointer=null;});},onPanCancel:()=>setState(()=>pointer=null),child:CustomPaint(size:size,painter:BoardPainter(editor.scene,editor.selected,pointer==null?null:editor.preview(tool,pointer!.dx,pointer!.dy),lineStart))));}))),
      if(!inPlay)...[
        const SizedBox(height:8),SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[for(final item in ['domino','ball','ramp','barrier','line','select','pan'])Padding(padding:const EdgeInsets.only(right:6),child:ChoiceChip(label:Text(item[0].toUpperCase()+item.substring(1)),selected:tool==item,onSelected:(_)=>setState((){tool=item;pointer=null;lineStart=null;})))])),
        Wrap(children:[action('Undo',Icons.undo,editor.canUndo?()=>setState(editor.undo):null),action('Redo',Icons.redo,editor.canRedo?()=>setState(editor.redo):null),action('Rotate 15°',Icons.rotate_right,editor.selection!=null?()=>setState(editor.rotate):null),action('Duplicate',Icons.copy,editor.selection!=null?()=>setState(editor.duplicate):null),action('Delete',Icons.delete_outline,editor.selection!=null?()=>setState(editor.delete):null),action('Demo row',Icons.view_week,()=>setState(()=>editor.replace(Scene.demo()))),action('Clear scene',Icons.clear_all,()=>setState(()=>editor.replace(Scene.empty))),action('Zoom in',Icons.zoom_in,()=>setState(()=>transform.value=Matrix4.identity()..scale((transform.value.getMaxScaleOnAxis()*1.25).clamp(.5,4.0).toDouble()))),action('Reset view',Icons.fit_screen,()=>setState(()=>transform.value=Matrix4.identity()))])],
      Text('${editor.scene.pieces.length}/150 pieces • ${inPlay?(paused?'PAUSED':'LIVE'):'EDIT'} • Offline',style:Theme.of(context).textTheme.labelMedium)
    ]))));
}
class BoardPainter extends CustomPainter {
  BoardPainter(this.scene,this.selected,this.preview,this.lineStart);
  final Scene scene; final String? selected; final Piece? preview; final Offset? lineStart;
  static double scale(Size s)=> (s.width/19<s.height/13?s.width/19:s.height/13);
  static Offset toWorld(Offset p,Size s)=>(p-Offset(s.width/2,s.height/2))/scale(s)+const Offset(0,-2);
  @override
  void paint(Canvas canvas,Size size){
    canvas.drawColor(const Color(0xFF14232C),BlendMode.src);canvas.save();canvas.translate(size.width/2,size.height/2);canvas.scale(scale(size));canvas.translate(0,2);
    final grid=Paint()..color=const Color(0xFF263D47)..strokeWidth=.025;
    for(double x=-9;x<=9;x+=.5)canvas.drawLine(Offset(x,-8),Offset(x,4),grid);
    for(double y=-8;y<=4;y+=.5)canvas.drawLine(Offset(-9,y),Offset(9,y),grid);
    canvas.drawRect(const Rect.fromLTRB(-9,4,9,4.44),Paint()..color=const Color(0xFF52727B));
    for(final p in scene.pieces)drawPiece(canvas,p,false);
    if(preview!=null)drawPiece(canvas,preview!,true);
    if(lineStart!=null)canvas.drawCircle(lineStart!, .2,Paint()..color=Colors.amber);
    canvas.restore();
  }
  void drawPiece(Canvas c,Piece p,bool ghost){c.save();c.translate(p.x,p.y);c.rotate(p.angle);final color=switch(p.type){'ball'=>const Color(0xFFFFBC66),'ramp'=>const Color(0xFF8798FF),'barrier'=>const Color(0xFFB0BEC5),_=>const Color(0xFF36D9B6)};final paint=Paint()..color=ghost?color.withAlpha(110):color;final rect=Rect.fromCenter(center:Offset.zero,width:p.width,height:p.height);if(p.type=='ball'){c.drawCircle(Offset.zero,p.width/2,paint);}else{c.drawRect(rect,paint);}if(p.id==selected&&!ghost)c.drawRect(rect.inflate(.08),Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=.06);c.restore();}
  @override bool shouldRepaint(covariant BoardPainter old)=>true;
}
