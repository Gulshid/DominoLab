import 'package:flame/game.dart' hide Matrix4;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import '../domain/challenge.dart';
import '../data/scene_store.dart';
import '../domain/scene.dart';
import '../domain/editor.dart';
import '../game/domino_game.dart';
import 'help.dart';

class Playground extends StatefulWidget {
  const Playground({super.key, required this.scene, this.challenge});
  final Scene scene;
  final Challenge? challenge;
  @override
  State<Playground> createState() => _PlaygroundState();
}
class _PlaygroundState extends State<Playground> {
  late final SceneEditor editor = SceneEditor(widget.scene);
  DominoGame? game;
  bool get inPlay => game != null;
  bool paused = false;
  bool success=false, sound=true, saving=false;
  String? savedId;
  String? savedName;
  String? savedSnapshot;
  String get snapshot => SceneCodec.encode(editor.scene);
  bool get dirty => snapshot != (savedSnapshot ?? SceneCodec.encode(widget.scene));
  final store=SceneStore();
  Future<void> save() async {
    if(saving)return;
    final controller=TextEditingController(text:savedName??editor.scene.name);
    final name=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Save creation'),content:TextField(controller:controller,maxLength:80,autofocus:true),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,controller.text.trim()),child:const Text('Save'))]));
    controller.dispose();
    if(!mounted||name==null||name.isEmpty)return;
    setState(()=>saving=true);
    try{final saved=await store.save(editor.scene,name,existingId:savedId??(widget.scene.id.startsWith('scene_')?widget.scene.id:null));if(!mounted)return;setState((){savedId=saved.id;savedName=saved.name;savedSnapshot=snapshot;});ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Creation saved locally')));}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Save failed: $e')));}
    finally{if(mounted)setState(()=>saving=false);}
  }
  Future<void> clearScene() async {
    if(editor.scene.pieces.isEmpty)return;
    final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Clear playground?'),content:const Text('Remove all pieces? You can undo this action.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Clear'))]));
    if(confirmed==true&&mounted)setState(()=>editor.replace(Scene(id:editor.scene.id,name:editor.scene.name,pieces:const [])));
  }
  void complete(int token){WidgetsBinding.instance.addPostFrameCallback((_){if(!mounted||token!=revision||!inPlay||success)return;setState(()=>success=true);if(sound)SystemSound.play(SystemSoundType.click);});}

  int revision = 0;
  String tool = 'domino';
  final transform = TransformationController();
  Offset? pointer, lineStart;
  @override
  void dispose(){transform.dispose();super.dispose();}
  void play(){if(editor.scene.pieces.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Add a piece before starting.')));return;}if(widget.challenge!=null&&editor.scene.pieces.length>widget.challenge!.limit){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Remove extra pieces before starting.')));return;}setState((){revision++;final token=revision;game=DominoGame(editor.scene,challenge:widget.challenge,onSuccess:()=>complete(token))..setPlaying(true);paused=false;success=false;});}
  void edit(){setState((){game?.setPlaying(false);game=null;paused=false;success=false;});}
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
  Widget build(BuildContext context)=>PopScope(
    canPop:!dirty||widget.challenge!=null,
    onPopInvokedWithResult:(didPop,result) async {
      if(didPop)return;
      final leave=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Discard unsaved changes?'),content:const Text('Your latest edits have not been saved.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Keep editing')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Discard'))]));
      if(leave==true&&mounted){setState(()=>savedSnapshot=snapshot);WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)Navigator.of(context).pop();});}
    },
    child:Scaffold(
    appBar:AppBar(title:Text(savedName??editor.scene.name),actions:[action('Lab guide',Icons.help_outline,()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const LabHelp()))),if(widget.challenge==null)action('Save',Icons.save_outlined,saving?null:save),action('Sound',sound?Icons.volume_up:Icons.volume_off,()=>setState(()=>sound=!sound)),action('Reset',Icons.restart_alt,reset)]),
    body:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Wrap(spacing:8,runSpacing:4,children:[FilledButton.icon(onPressed:inPlay?edit:null,icon:const Icon(Icons.edit),label:const Text('Edit')),FilledButton.icon(onPressed:inPlay?null:play,icon:const Icon(Icons.play_arrow),label:const Text('Start')),if(inPlay) OutlinedButton.icon(onPressed:()=>setState((){paused=!paused;game!.setPlaying(!paused);}),icon:Icon(paused?Icons.play_arrow:Icons.pause),label:Text(paused?'Resume':'Pause'))]),
      if(widget.challenge!=null) Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Text('${widget.challenge!.description} • ${editor.scene.pieces.length}/${widget.challenge!.limit} pieces')),
      if(success) const _Victory(),
      const SizedBox(height:8),Text(inPlay?(paused?'Paused · resume to continue':'Tap any domino or ball to trigger motion. Reset to replay.'):tool=='line'?'Tap the first and last positions for a horizontal row.':tool=='pan'?'Drag to pan, pinch to zoom.':'Choose a tool, then tap the grid. Drag briefly to preview placement.'),
      const SizedBox(height:8),
      Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(16),child:inPlay?GameWidget(key:ValueKey(revision),game:game!):LayoutBuilder(builder:(context,box){final size=Size(box.maxWidth,box.maxHeight);return InteractiveViewer(transformationController:transform,panEnabled:tool=='pan',scaleEnabled:tool=='pan',minScale:.5,maxScale:4,boundaryMargin:const EdgeInsets.all(200),child:GestureDetector(behavior:HitTestBehavior.opaque,onTapUp:tool=='pan'?null:(d)=>tap(d.localPosition,size),onPanStart:tool=='pan'||tool=='select'||tool=='line'?null:(d)=>setState(()=>pointer=BoardPainter.toWorld(d.localPosition,size)),onPanUpdate:tool=='pan'||tool=='select'||tool=='line'?null:(d)=>setState(()=>pointer=BoardPainter.toWorld(d.localPosition,size)),onPanEnd:tool=='pan'||tool=='select'||tool=='line'?null:(_){final p=pointer;if(p!=null)setState((){editor.add(tool,p.dx,p.dy);pointer=null;});},onPanCancel:()=>setState(()=>pointer=null),child:CustomPaint(size:size,painter:BoardPainter(editor.scene,editor.selected,pointer==null?null:editor.preview(tool,pointer!.dx,pointer!.dy),lineStart,widget.challenge))));}))),
      if(!inPlay)...[
        const SizedBox(height:8),SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[for(final item in ['domino','ball','ramp','barrier','line','select','pan'])Padding(padding:const EdgeInsets.only(right:6),child:ChoiceChip(label:Text(item[0].toUpperCase()+item.substring(1)),selected:tool==item,onSelected:(_)=>setState((){tool=item;pointer=null;lineStart=null;})))])),
        Wrap(children:[action('Undo',Icons.undo,editor.canUndo?()=>setState(editor.undo):null),action('Redo',Icons.redo,editor.canRedo?()=>setState(editor.redo):null),action('Rotate 15°',Icons.rotate_right,editor.selection!=null?()=>setState(editor.rotate):null),action('Duplicate',Icons.copy,editor.selection!=null?()=>setState(editor.duplicate):null),action('Delete',Icons.delete_outline,editor.selection!=null?()=>setState(editor.delete):null),if(widget.challenge==null)action('Demo row',Icons.view_week,()=>setState(()=>editor.replace(Scene.demo()))),action('Clear scene',Icons.clear_all,clearScene),action('Zoom in',Icons.zoom_in,()=>setState(()=>transform.value=Matrix4.identity()..scale((transform.value.getMaxScaleOnAxis()*1.25).clamp(.5,4.0).toDouble()))),action('Reset view',Icons.fit_screen,()=>setState(()=>transform.value=Matrix4.identity()))])],
      Text('${editor.scene.pieces.length}/150 pieces • ${inPlay?(paused?'PAUSED':'LIVE'):'EDIT'} • Offline',style:Theme.of(context).textTheme.labelMedium)
    ])))));
}
class BoardPainter extends CustomPainter {
  BoardPainter(this.scene,this.selected,this.preview,this.lineStart,[this.challenge]);
  final Challenge? challenge;
  final Scene scene; final String? selected; final Piece? preview; final Offset? lineStart;
  static double scale(Size s)=> (s.width/19<s.height/13?s.width/19:s.height/13);
  static Offset toWorld(Offset p,Size s)=>(p-Offset(s.width/2,s.height/2))/scale(s)+const Offset(0,-2);
  @override
  void paint(Canvas canvas,Size size){
    canvas.drawColor(const Color(0xFF14232C),BlendMode.src);canvas.save();canvas.translate(size.width/2,size.height/2);canvas.scale(scale(size));canvas.translate(0,2);
    final grid=Paint()..color=const Color(0xFF263D47)..strokeWidth=.025;
    for(double x=-9;x<=9;x+=.5)canvas.drawLine(Offset(x,-8),Offset(x,4),grid);
    for(double y=-8;y<=4;y+=.5)canvas.drawLine(Offset(-9,y),Offset(9,y),grid);
    final floorPaint=Paint()..color=const Color(0xFF52727B);
    if(challenge?.gap==true){canvas.drawRect(const Rect.fromLTRB(-9,4,-2,4.44),floorPaint);canvas.drawRect(const Rect.fromLTRB(2,4,9,4.44),floorPaint);}else{canvas.drawRect(const Rect.fromLTRB(-9,4,9,4.44),floorPaint);}
    if(challenge!=null)canvas.drawCircle(Offset(challenge!.x,challenge!.y),Challenge.radius,Paint()..color=const Color(0xFFFFD166));
    for(final p in scene.pieces)drawPiece(canvas,p,false);
    if(preview!=null)drawPiece(canvas,preview!,true);
    if(lineStart!=null)canvas.drawCircle(lineStart!, .2,Paint()..color=Colors.amber);
    canvas.restore();
  }
  void drawPiece(Canvas c,Piece p,bool ghost){c.save();c.translate(p.x,p.y);c.rotate(p.angle);final color=switch(p.type){'ball'=>const Color(0xFFFFBC66),'ramp'=>const Color(0xFF8798FF),'barrier'=>const Color(0xFFB0BEC5),_=>const Color(0xFF36D9B6)};final paint=Paint()..color=ghost?color.withAlpha(110):color;final rect=Rect.fromCenter(center:Offset.zero,width:p.width,height:p.height);if(p.type=='ball'){c.drawCircle(Offset.zero,p.width/2,paint);}else{c.drawRect(rect,paint);}if(p.id==selected&&!ghost)c.drawRect(rect.inflate(.08),Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=.06);c.restore();}
  @override bool shouldRepaint(covariant BoardPainter old)=>true;
}

class _Victory extends StatelessWidget {
  const _Victory();
  @override Widget build(BuildContext context)=>TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:1100),builder:(context,t,child)=>CustomPaint(foregroundPainter:_Sparkles(t),child:child),child:const Card(child:Padding(padding:EdgeInsets.all(14),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.emoji_events,color:Colors.amber),SizedBox(width:8),Text('Challenge complete!',style:TextStyle(fontWeight:FontWeight.bold))]))));
}
class _Sparkles extends CustomPainter {
  _Sparkles(this.t);final double t;
  @override void paint(Canvas c,Size s){for(var i=0;i<20;i++){final a=i*math.pi/10;final p=Offset(s.width/2+math.cos(a)*t*s.width*.45,s.height/2+math.sin(a)*t*30);c.drawCircle(p,3,Paint()..color=Colors.amber.withAlpha(((1-t)*255).round()));}}
  @override bool shouldRepaint(covariant _Sparkles old)=>old.t!=t;
}
