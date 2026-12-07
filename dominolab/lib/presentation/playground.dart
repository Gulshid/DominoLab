import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../domain/scene.dart';
import '../game/domino_game.dart';
class Playground extends StatefulWidget {
  const Playground({super.key, required this.scene});
  final Scene scene;
  @override
  State<Playground> createState() => _PlaygroundState();
}
class _PlaygroundState extends State<Playground> {
  late DominoGame game;
  bool playing = false;
  int revision = 0;
  @override
  void initState() { super.initState(); game = DominoGame(widget.scene); }
  void load(Scene scene) => setState(() { game = DominoGame(scene); playing = false; revision++; });
  void mode(bool value) => setState(() { playing = value; game.setPlaying(value); });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(game.scene.name), actions: [IconButton(tooltip: 'Reset layout', onPressed: () => load(game.scene), icon: const Icon(Icons.restart_alt))]),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SegmentedButton<bool>(segments: const [ButtonSegment(value: false, label: Text('Edit'), icon: Icon(Icons.edit_outlined)), ButtonSegment(value: true, label: Text('Play'), icon: Icon(Icons.play_arrow))], selected: {playing}, onSelectionChanged: (v) => mode(v.first)),
      const SizedBox(height: 12), Text(playing ? 'Tap the amber domino to start the chain.' : 'Edit mode · physics paused. Custom placement arrives in Phase 3.'), const SizedBox(height: 12),
      Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Stack(children: [Positioned.fill(child: GameWidget(key: ValueKey(revision), game: game)), if (game.scene.pieces.isEmpty) Center(child: FilledButton.tonalIcon(onPressed: () => load(Scene.demo()), icon: const Icon(Icons.view_week), label: const Text('Load demo row')))]))),
      const SizedBox(height: 12), Wrap(spacing: 8, runSpacing: 8, children: [ActionChip(avatar: const Icon(Icons.view_week), label: const Text('Demo row'), onPressed: () => load(Scene.demo())), ActionChip(avatar: const Icon(Icons.clear), label: const Text('Empty'), onPressed: () => load(Scene.empty)), const Chip(label: Text('Ball · later')), const Chip(label: Text('Ramp · later'))]),
      const SizedBox(height: 8), Text('${game.scene.pieces.length} pieces  •  ${playing ? 'LIVE' : 'EDIT'}  •  Offline', style: Theme.of(context).textTheme.labelMedium),
    ]))),
  );
}
