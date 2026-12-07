import 'package:flame/game.dart' hide Matrix4;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../challenges/domain/challenge.dart';
import '../../library/data/scene_store.dart';
import '../domain/entities/scene.dart';
import '../domain/services/editor.dart';
import '../engine/domino_game.dart';
import '../../guide/presentation/help.dart';
import '../../../core/theme/lab_theme.dart';
import 'widgets/board_painter.dart';
import 'widgets/victory.dart';
import 'widgets/tool_palette.dart';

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
    setState(() { saving = true; });
    try {
      final name = await showDialog<String>(
        context: context,
        builder: (_) => _SaveCreationDialog(initialName: savedName ?? editor.scene.name),
      );
      if (!mounted || name == null || name.isEmpty) return;
      final layout = editor.scene;
      final layoutSnapshot = SceneCodec.encode(layout);
      final saved = await store.save(layout, name, existingId: savedId ?? (widget.scene.id.startsWith('scene_') ? widget.scene.id : null));
      if (!mounted) return;
      setState(() { savedId = saved.id; savedName = saved.name; savedSnapshot = layoutSnapshot; });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Creation saved locally')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e is MissingPluginException ? 'Local storage unavailable. Fully rebuild and restart the app.' : 'Save failed: $e')));
    } finally {
      if (mounted) setState(() { saving = false; });
    }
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
    appBar:AppBar(title:Text(savedName??editor.scene.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:18)),actions:[if(widget.challenge==null)action('Save creation',Icons.save_outlined,saving?null:save),PopupMenuButton<String>(tooltip:'More options',onSelected:(v){if(v=='guide')Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const LabHelp()));if(v=='sound')setState(()=>sound=!sound);if(v=='clear')clearScene();if(v=='demo')setState(()=>editor.replace(Scene(id:editor.scene.id,name:editor.scene.name,pieces:Scene.demo().pieces)));if(v=='view')reset();},itemBuilder:(_)=>[const PopupMenuItem(value:'guide',child:Text('How to play')),PopupMenuItem(value:'sound',child:Text(sound?'Mute effects':'Enable effects')),if(!inPlay)...[const PopupMenuItem(value:'view',child:Text('Reset view')),const PopupMenuItem(value:'clear',child:Text('Clear playground')),if(widget.challenge==null)const PopupMenuItem(value:'demo',child:Text('Load demo row'))]])]),
    body:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),decoration:BoxDecoration(color:LabTheme.panel,borderRadius:BorderRadius.circular(20)),child:Text(inPlay?(paused?'PAUSED':'SIMULATING'):'DESIGN MODE',style:const TextStyle(color:LabTheme.mint,fontSize:11,fontWeight:FontWeight.w700,letterSpacing:1))),const Spacer(),Text('${editor.scene.pieces.length}/${widget.challenge?.limit??150} pieces',style:const TextStyle(color:LabTheme.muted))]),
      const SizedBox(height:10),
      Row(children:[Expanded(child:FilledButton.icon(onPressed:inPlay?edit:play,icon:Icon(inPlay?Icons.edit_outlined:Icons.play_arrow_rounded),label:Text(inPlay?'Edit layout':'Run simulation'))),if(inPlay)...[const SizedBox(width:8),action(paused?'Resume':'Pause',paused?Icons.play_arrow:Icons.pause,()=>setState((){paused=!paused;game!.setPlaying(!paused);})),action('Replay',Icons.replay_rounded,reset)] ]),
      if(widget.challenge!=null) Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Text('${widget.challenge!.description} • ${editor.scene.pieces.length}/${widget.challenge!.limit} pieces')),
      if(success) const Victory(),
      const SizedBox(height:8),Text(inPlay?(paused?'Paused · resume to continue':'Tap any domino or ball to trigger motion. Reset to replay.'):tool=='line'?'Tap the first and last positions for a horizontal row.':tool=='pan'?'Drag to pan, pinch to zoom.':tool=='select'?'Tap a piece to edit it.':'Tap the grid to place a $tool.'),
      const SizedBox(height:8),
      Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(16),child:inPlay?GameWidget(key:ValueKey(revision),game:game!):LayoutBuilder(builder:(context,box){final size=Size(box.maxWidth,box.maxHeight);return InteractiveViewer(transformationController:transform,panEnabled:tool=='pan',scaleEnabled:tool=='pan',minScale:.5,maxScale:4,boundaryMargin:const EdgeInsets.all(200),child:GestureDetector(behavior:HitTestBehavior.opaque,onTapUp:tool=='pan'?null:(d)=>tap(d.localPosition,size),onPanStart:tool=='pan'||tool=='select'||tool=='line'?null:(d)=>setState(()=>pointer=BoardPainter.toWorld(d.localPosition,size)),onPanUpdate:tool=='pan'||tool=='select'||tool=='line'?null:(d)=>setState(()=>pointer=BoardPainter.toWorld(d.localPosition,size)),onPanEnd:tool=='pan'||tool=='select'||tool=='line'?null:(_){final p=pointer;if(p!=null)setState((){editor.add(tool,p.dx,p.dy);pointer=null;});},onPanCancel:()=>setState(()=>pointer=null),child:CustomPaint(size:size,painter:BoardPainter(editor.scene,editor.selected,pointer==null?null:editor.preview(tool,pointer!.dx,pointer!.dy),lineStart,widget.challenge))));}))),
      if(!inPlay)...[
        const SizedBox(height:8),ToolPalette(selected:tool,onSelect:(item)=>setState((){tool=item;pointer=null;lineStart=null;})),
        Row(children:[action('Undo',Icons.undo,editor.canUndo?()=>setState(editor.undo):null),action('Redo',Icons.redo,editor.canRedo?()=>setState(editor.redo):null),const Spacer(),if(editor.selection!=null)...[action('Rotate 15°',Icons.rotate_right,()=>setState(editor.rotate)),action('Duplicate',Icons.copy,()=>setState(editor.duplicate)),action('Delete',Icons.delete_outline,()=>setState(editor.delete))]else if(tool=='pan')action('Reset view',Icons.fit_screen,reset)])],
    ])))));
}

// The dialog owns its controller until its route and TextField are disposed.
class _SaveCreationDialog extends StatefulWidget {
  const _SaveCreationDialog({required this.initialName});
  final String initialName;
  @override
  State<_SaveCreationDialog> createState() => _SaveCreationDialogState();
}
class _SaveCreationDialogState extends State<_SaveCreationDialog> {
  late final TextEditingController controller = TextEditingController(text: widget.initialName);
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  void submit() { final name = controller.text.trim(); if (name.isNotEmpty) Navigator.pop(context, name); }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Save creation'),
    content: TextField(controller: controller, maxLength: 80, autofocus: true, onSubmitted: (_) => submit(), decoration: const InputDecoration(labelText: 'Creation name')),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: submit, child: const Text('Save'))],
  );
}
