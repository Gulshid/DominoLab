import 'package:flutter/material.dart';
import '../domain/scene.dart';
import '../domain/challenge.dart';
import '../data/scene_store.dart';
import 'playground.dart';
import 'help.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{
  int tab=0;
  String query='';
  final store=SceneStore();
  late Future<List<Scene>> saved=store.list();
  void refresh()=>setState(()=>saved=store.list());
  Future<void> open(Scene scene,{Challenge? challenge}) async {await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>Playground(scene:scene,challenge:challenge)));if(mounted)refresh();}
  Future<void> remove(Scene scene) async {final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete creation?'),content:Text(scene.name),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));if(yes!=true||!mounted)return;try{await store.delete(scene.id);if(mounted)refresh();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Delete failed: $e')));}}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('DominoLab',style:TextStyle(fontWeight:FontWeight.w800)),actions:[IconButton(tooltip:'Lab guide',onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const LabHelp())),icon:const Icon(Icons.help_outline))]),
    body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:tab==0?[
      Text('Build something\nin motion.',style:Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('An offline physics sandbox. Design, experiment and discover.'),const SizedBox(height:16),
      const _LabBanner(),
      const SizedBox(height:16),
      FilledButton.icon(onPressed:()=>open(Scene.empty),icon:const Icon(Icons.add),label:const Text('New playground')),
      const SizedBox(height:24),Text('Starter lab',style:Theme.of(context).textTheme.titleLarge),Card(child:ListTile(leading:const Icon(Icons.view_week),title:const Text('First chain reaction'),subtitle:const Text('10 dominoes · interactive physics demo'),onTap:()=>open(Scene.demo()))),
      const SizedBox(height:20),Row(children:[Expanded(child:Text('Saved creations',style:Theme.of(context).textTheme.titleLarge)),IconButton(onPressed:refresh,icon:const Icon(Icons.refresh))]),
      TextField(onChanged:(value)=>setState(()=>query=value),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search saved creations')),const SizedBox(height:8),
      FutureBuilder<List<Scene>>(future:saved,builder:(context,snapshot){if(snapshot.connectionState!=ConnectionState.done)return const LinearProgressIndicator();if(snapshot.hasError)return Text('Unable to load scenes: ${snapshot.error}');final scenes=snapshot.data??[];if(scenes.isEmpty)return const Text('No saved scenes yet. Save a creation from the playground.');final filtered=scenes.where((s)=>s.name.toLowerCase().contains(query.trim().toLowerCase())).toList();if(filtered.isEmpty)return const Text('No matching creations.');return Column(children:[for(final scene in filtered)Card(child:ListTile(leading:const Icon(Icons.folder_outlined),title:Text(scene.name),subtitle:Text('${scene.pieces.length} pieces'),onTap:()=>open(scene),trailing:IconButton(tooltip:'Delete creation',icon:const Icon(Icons.delete_outline),onPressed:()=>remove(scene))))]);}),
    ]:[Text('Challenges',style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:8),const Text('Build a chain reaction and hit the gold target.'),const SizedBox(height:16),for(final c in Challenge.all)Card(child:ListTile(contentPadding:const EdgeInsets.all(16),leading:const Icon(Icons.emoji_events_outlined,color:Colors.amber),title:Text(c.title),subtitle:Text('${c.description}\nLimit: ${c.limit} pieces'),trailing:const Icon(Icons.arrow_forward),onTap:()=>open(c.starter,challenge:c)))])),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.dashboard_outlined),label:'Gallery'),NavigationDestination(icon:Icon(Icons.emoji_events_outlined),label:'Challenges')]),
  );
}

class _LabBanner extends StatelessWidget {
  const _LabBanner();
  @override Widget build(BuildContext context)=>Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(gradient: const LinearGradient(colors:[Color(0xFF234B4C),Color(0xFF192630)]),borderRadius:BorderRadius.circular(22)),
    child: Row(children:[const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('YOUR PHYSICS LAB',style:TextStyle(color:Color(0xFF36D9B6),fontWeight:FontWeight.bold,letterSpacing:1.4)),SizedBox(height:8),Text('Small pieces. Big reactions.',style:TextStyle(fontSize:20,fontWeight:FontWeight.w700)),SizedBox(height:6),Text('Create without limits of connectivity.') ])),const SizedBox(width:12),SizedBox(width:86,height:88,child:CustomPaint(painter:_DominoArt()))]));
}
class _DominoArt extends CustomPainter {
  @override void paint(Canvas canvas,Size size){
    final colors=[const Color(0xFF36D9B6),const Color(0xFF8798FF),const Color(0xFFFFBC66)];
    for(var i=0;i<3;i++){canvas.save();canvas.translate(14+i*23,65);canvas.rotate(-.2-i*.22);canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-8,-54,16,54),const Radius.circular(4)),Paint()..color=colors[i]);canvas.restore();}
  }
  @override bool shouldRepaint(covariant _DominoArt oldDelegate)=>false;
}
