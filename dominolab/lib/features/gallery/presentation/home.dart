import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/lab_theme.dart';
import '../../../core/widgets/domino_mark.dart';
import '../../playground/domain/entities/scene.dart';
import '../../challenges/domain/challenge.dart';
import '../../library/data/scene_store.dart';
import '../../playground/presentation/playground.dart';
import '../../guide/presentation/help.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{
  int tab=0;
  String query='';
  final store=SceneStore();
  Future<List<Scene>>? saved;
  Future<List<Scene>> loadScenes() {
    final future = store.list();
    // Observe errors even when the Creations tab is not mounted.
    future.then<void>((_) {}, onError: (Object error, StackTrace stack) {});
    return future;
  }
  void refresh() {
    if (!mounted) return;
    setState(() { saved = loadScenes(); });
  }
  void selectTab(int index) {
    setState(() { tab = index; if (index == 2 && saved == null) saved = loadScenes(); });
  }
  Future<void> open(Scene scene,{Challenge? challenge}) async {await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>Playground(scene:scene,challenge:challenge)));if(mounted && tab == 2)refresh();}
  Future<void> remove(Scene scene) async {final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete creation?'),content:Text(scene.name),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));if(yes!=true||!mounted)return;try{await store.delete(scene.id);if(mounted)refresh();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Delete failed: $e')));}}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('DominoLab',style:TextStyle(fontWeight:FontWeight.w800,letterSpacing:-1)),actions:[IconButton(tooltip:'How to play',onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const LabHelp())),icon:const Icon(Icons.help_outline_rounded))]),
    body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:760),child:ListView(padding:const EdgeInsets.fromLTRB(20,12,20,24),children:tab==0?[
      Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF30472A),LabTheme.panel]),border:Border.all(color:LabTheme.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Align(alignment:Alignment.centerRight,child:DominoMark()),const Text('THE PHYSICS STUDIO',style:TextStyle(color:LabTheme.mint,fontSize:11,letterSpacing:2,fontWeight:FontWeight.w700)),const SizedBox(height:10),const Text('Make something\nmove.',style:TextStyle(fontSize:36,height:1.05,fontWeight:FontWeight.w800,letterSpacing:-1.6)),const SizedBox(height:12),const Text('Build a chain reaction, one piece at a time.',style:TextStyle(color:LabTheme.muted)),const SizedBox(height:22),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>open(Scene.empty),icon:const Icon(Icons.add_rounded),label:const Text('Create playground')))])),
      const SizedBox(height:28),const Text('Try an experiment',style:TextStyle(fontSize:22,fontWeight:FontWeight.w700)),const SizedBox(height:12),_Tile(icon:Icons.view_week_rounded,title:'The first fall',subtitle:'10 dominoes • Ready to play',onTap:()=>open(Scene.demo())),const SizedBox(height:12),_Tile(icon:Icons.flag_outlined,title:'Test your skills',subtitle:'Three physics challenges',onTap:()=>setState(()=>tab=1)),
    ]:tab==1?[
      const Text('Challenges',style:TextStyle(fontSize:32,fontWeight:FontWeight.w800,letterSpacing:-1)),const SizedBox(height:8),const Text('Reach the target. Make every piece count.',style:TextStyle(color:LabTheme.muted)),const SizedBox(height:24),for(final (i,c) in Challenge.all.indexed)Padding(padding:const EdgeInsets.only(bottom:12),child:_Tile(icon:[Icons.gps_fixed,Icons.looks_5_outlined,Icons.swap_horiz_rounded][i],title:c.title,subtitle:'${c.description}\n${c.limit} piece limit',onTap:()=>open(c.starter,challenge:c))),
    ]:[
      const Text('Your creations',style:TextStyle(fontSize:32,fontWeight:FontWeight.w800,letterSpacing:-1)),const SizedBox(height:8),const Text('Pick up where you left off.',style:TextStyle(color:LabTheme.muted)),const SizedBox(height:24),
      FutureBuilder<List<Scene>>(future:saved,builder:(context,snapshot){if(snapshot.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());if(snapshot.hasError)return Column(children:[Text(snapshot.error is MissingPluginException ? 'Local storage is unavailable. Restart the app after rebuilding native plugins.' : 'Could not load creations.'),TextButton(onPressed:refresh,child:const Text('Try again'))]);final scenes=snapshot.data??[];if(scenes.isEmpty)return Padding(padding:const EdgeInsets.symmetric(vertical:40),child:Column(children:[const Icon(Icons.layers_outlined,size:56,color:LabTheme.muted),const SizedBox(height:16),const Text('No creations yet',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('Your saved playgrounds will appear here.'),const SizedBox(height:20),FilledButton(onPressed:()=>open(Scene.empty),child:const Text('Create your first scene'))]));final filtered=scenes.where((s)=>scenes.length<=4||s.name.toLowerCase().contains(query.trim().toLowerCase())).toList();return Column(children:[if(scenes.length>4)...[TextField(onChanged:(value)=>setState(()=>query=value),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search creations')),const SizedBox(height:16)],if(filtered.isEmpty)const Text('No matching creations.'),for(final scene in filtered)Padding(padding:const EdgeInsets.only(bottom:10),child:_Tile(icon:Icons.layers_outlined,title:scene.name,subtitle:'${scene.pieces.length} pieces',onTap:()=>open(scene),trailing:PopupMenuButton<String>(tooltip:'Creation options',onSelected:(_)=>remove(scene),itemBuilder:(_)=>const [PopupMenuItem(value:'delete',child:Text('Delete creation'))]))) ]);}),
    ])))),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:selectTab,destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Studio'),NavigationDestination(icon:Icon(Icons.flag_outlined),selectedIcon:Icon(Icons.flag_rounded),label:'Challenges'),NavigationDestination(icon:Icon(Icons.layers_outlined),selectedIcon:Icon(Icons.layers_rounded),label:'Creations')]),
  );
}
class _Tile extends StatelessWidget {
 const _Tile({required this.icon,required this.title,required this.subtitle,required this.onTap,this.trailing});final IconData icon;final String title,subtitle;final VoidCallback onTap;final Widget? trailing;
 @override Widget build(BuildContext context)=>Material(color:LabTheme.panel,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:const BorderSide(color:LabTheme.border)),clipBehavior:Clip.antiAlias,child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:10),leading:Container(width:48,height:48,decoration:BoxDecoration(color:LabTheme.bg,borderRadius:BorderRadius.circular(14)),child:Icon(icon,color:LabTheme.mint)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text(subtitle,style:const TextStyle(color:LabTheme.muted)),trailing:trailing??const Icon(Icons.chevron_right_rounded),onTap:onTap));
}
