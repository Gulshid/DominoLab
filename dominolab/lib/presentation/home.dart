import 'package:flutter/material.dart';
import '../domain/scene.dart';
import '../domain/challenge.dart';
import '../data/scene_store.dart';
import 'playground.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{
  int tab=0;
  final store=SceneStore();
  late Future<List<Scene>> saved=store.list();
  void refresh()=>setState(()=>saved=store.list());
  Future<void> open(Scene scene,{Challenge? challenge}) async {await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>Playground(scene:scene,challenge:challenge)));if(mounted)refresh();}
  Future<void> remove(Scene scene) async {final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete creation?'),content:Text(scene.name),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));if(yes!=true||!mounted)return;try{await store.delete(scene.id);if(mounted)refresh();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Delete failed: $e')));}}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('DominoLab',style:TextStyle(fontWeight:FontWeight.w800)),actions:const [Padding(padding:EdgeInsets.all(16),child:Icon(Icons.bolt,color:Color(0xFF36D9B6)))]),
    body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:tab==0?[
      Text('Build something\nin motion.',style:Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('An offline physics sandbox. Design, experiment and discover.'),const SizedBox(height:24),
      FilledButton.icon(onPressed:()=>open(Scene.empty),icon:const Icon(Icons.add),label:const Text('New playground')),
      const SizedBox(height:24),Text('Starter lab',style:Theme.of(context).textTheme.titleLarge),Card(child:ListTile(leading:const Icon(Icons.view_week),title:const Text('First chain reaction'),subtitle:const Text('10 dominoes · interactive physics demo'),onTap:()=>open(Scene.demo()))),
      const SizedBox(height:20),Row(children:[Expanded(child:Text('Saved creations',style:Theme.of(context).textTheme.titleLarge)),IconButton(onPressed:refresh,icon:const Icon(Icons.refresh))]),
      FutureBuilder<List<Scene>>(future:saved,builder:(context,snapshot){if(snapshot.connectionState!=ConnectionState.done)return const LinearProgressIndicator();if(snapshot.hasError)return Text('Unable to load scenes: ${snapshot.error}');final scenes=snapshot.data??[];if(scenes.isEmpty)return const Text('No saved scenes yet. Save a creation from the playground.');return Column(children:[for(final scene in scenes)Card(child:ListTile(leading:const Icon(Icons.folder_outlined),title:Text(scene.name),subtitle:Text('${scene.pieces.length} pieces'),onTap:()=>open(scene),trailing:IconButton(tooltip:'Delete creation',icon:const Icon(Icons.delete_outline),onPressed:()=>remove(scene))))]);}),
    ]:[Text('Challenges',style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:8),const Text('Build a chain reaction and hit the gold target.'),const SizedBox(height:16),for(final c in Challenge.all)Card(child:ListTile(contentPadding:const EdgeInsets.all(16),leading:const Icon(Icons.emoji_events_outlined,color:Colors.amber),title:Text(c.title),subtitle:Text('${c.description}\nLimit: ${c.limit} pieces'),trailing:const Icon(Icons.arrow_forward),onTap:()=>open(c.starter,challenge:c)))])),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.dashboard_outlined),label:'Gallery'),NavigationDestination(icon:Icon(Icons.emoji_events_outlined),label:'Challenges')]),
  );
}
