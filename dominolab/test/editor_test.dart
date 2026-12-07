
import 'package:dominolab/features/playground/domain/entities/scene.dart';
import 'package:dominolab/features/playground/domain/services/editor.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
 test('placement, selection, undo and redo',(){final e=SceneEditor(Scene.empty);e.add('domino',.13,3);expect(e.selection!.x,.25);e.rotate();expect(e.selection!.angle,greaterThan(0));e.duplicate();expect(e.scene.pieces.length,2);e.delete();expect(e.scene.pieces.length,1);e.undo();expect(e.scene.pieces.length,2);e.redo();expect(e.scene.pieces.length,1);});
 test('line is one undoable command',(){final e=SceneEditor(Scene.empty);e.line(-4,3,4);expect(e.scene.pieces.length,6);e.undo();expect(e.scene.pieces,isEmpty);});
 test('types and floor bounds',(){final e=SceneEditor(Scene.empty);for(final t in ['ball','ramp','barrier']){e.add(t,0,9);}expect(e.scene.pieces.map((p)=>p.type),['ball','ramp','barrier']);expect(e.scene.pieces.every((p)=>p.y<Scene.floorY),isTrue);});
}
