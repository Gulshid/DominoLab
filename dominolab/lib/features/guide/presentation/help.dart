import 'package:flutter/material.dart';

class LabHelp extends StatelessWidget {
  const LabHelp({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Lab guide')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Text('Build. Trigger. Discover.', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 12),
      const Text('DominoLab is your private, offline physics playground. Experiment freely.'),
      const SizedBox(height: 20),
      for (final (icon, title, description) in const [
        (Icons.edit_outlined, 'Design a scene', 'Choose a piece and tap the grid. Drag to preview before placing. Use Line to place a horizontal row with two taps.'),
        (Icons.touch_app_outlined, 'Edit pieces', 'Choose Select, tap a piece, then rotate, duplicate or delete it. Undo and redo restore previous layouts.'),
        (Icons.open_with, 'Explore the board', 'Choose Pan to move around and pinch to zoom. Reset view returns to the default view.'),
        (Icons.play_circle_outline, 'Run the experiment', 'Tap Start, then tap a domino or ball to apply an impulse. Pause freezes motion. Reset replays the original layout.'),
        (Icons.flag_outlined, 'Try a challenge', 'Hit the golden target with a moving domino or ball while respecting the piece limit.'),
        (Icons.save_outlined, 'Keep your work', 'Save sandbox creations locally. Find them in the gallery after restarting. The initial layout is saved, not live physics positions.'),
      ]) Card(child: ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(description), contentPadding: const EdgeInsets.all(16))),
      const SizedBox(height: 16),
      const Text('Tip: Start with the demo row and experiment with spacing before building larger scenes.'),
    ]),
  );
}
