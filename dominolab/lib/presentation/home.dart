import 'package:flutter/material.dart';
import '../domain/scene.dart';
import 'playground.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  void open(Scene scene) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => Playground(scene: scene)));
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('DominoLab', style: TextStyle(fontWeight: FontWeight.w800)), actions: const [Padding(padding: EdgeInsets.all(16), child: Icon(Icons.bolt, color: Color(0xFF36D9B6)))]),
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: tab == 0 ? [
      Text('Build something\nin motion.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), const Text('An offline physics sandbox. Design, experiment and discover.'), const SizedBox(height: 24),
      FilledButton.icon(onPressed: () => open(Scene.empty), icon: const Icon(Icons.add), label: const Text('New playground')),
      const SizedBox(height: 24), Text('Starter lab', style: Theme.of(context).textTheme.titleLarge),
      Card(child: ListTile(contentPadding: const EdgeInsets.all(18), leading: const Icon(Icons.view_week, size: 36), title: const Text('First chain reaction'), subtitle: const Text('10 dominoes · interactive physics demo'), trailing: const Icon(Icons.arrow_forward), onTap: () => open(Scene.demo()))),
      const SizedBox(height: 20), Text('Saved creations', style: Theme.of(context).textTheme.titleLarge), const Text('No saved scenes yet. Local saving arrives in Phase 6.'),
    ] : [Text('Challenges', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 8), const Text('Preview of upcoming experiments. Challenge scoring unlocks in Phase 5.'), const SizedBox(height: 16), for (final title in ['Reach the target', 'Limited pieces', 'Cross the gap']) Card(child: ListTile(leading: const Icon(Icons.lock_outline), title: Text(title), subtitle: const Text('Coming in Phase 5')))])),
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i), destinations: const [NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Gallery'), NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Challenges')]),
  );
}
