import 'dart:io';
import 'dart:convert';
import 'package:dominolab/features/challenges/domain/challenge.dart';
import 'package:dominolab/features/library/data/scene_codec.dart';
import 'package:dominolab/features/library/data/scene_store.dart';
import 'package:dominolab/features/playground/domain/entities/scene.dart';
import 'package:dominolab/features/playground/domain/services/editor.dart';
import 'package:flutter_test/flutter_test.dart';
void main(){
 test('challenge only completes once after a dynamic contact and trigger',(){final r=ChallengeRun(Challenge.all.first,10);expect(r.contact(dynamicPiece:true),false);r.armed=true;expect(r.contact(dynamicPiece:false),false);expect(r.contact(dynamicPiece:true),true);expect(r.contact(dynamicPiece:true),false);});
 test('piece limit enforced',(){final r=ChallengeRun(Challenge.all[1],6)..armed=true;expect(r.contact(dynamicPiece:true),false);});
 test('scene round trip',(){final s=Scene.demo();expect(SceneCodec.decode(SceneCodec.encode(s)).toJson(),s.toJson());});
 test('invalid version and duplicate IDs rejected',(){expect(()=>SceneCodec.decode('{"version":2}'),throwsFormatException);final s=Scene(id:'x',name:'x',pieces:[Scene.demo().pieces.first,Scene.demo().pieces.first]);expect(()=>SceneCodec.decode(SceneCodec.encode(s)),throwsFormatException);});
 test('unknown piece type rejected',(){final data=jsonDecode(SceneCodec.encode(Scene.demo()));data['scene']['pieces'][0]['type']='unknown';expect(()=>SceneCodec.decode(jsonEncode(data)),throwsFormatException);});
 test('save reload update and delete',()async{final dir=await Directory.systemTemp.createTemp('dominolab_test');try{final store=SceneStore(directory:dir);final s=await store.save(Scene.demo(),'Demo');expect((await SceneStore(directory:dir).list()).single.toJson(),s.toJson());await store.save(Scene.empty,'Updated',existingId:s.id);expect((await store.list()).single.pieces,isEmpty);await store.delete(s.id);expect(await store.list(),isEmpty);}finally{await dir.delete(recursive:true);}});
 test('editor cap and snapshot replay',(){final e=SceneEditor(Scene.empty);for(var i=0;i<155;i++){e.add('ball',0,0);}expect(e.scene.pieces.length,150);final initial=e.scene;e.delete();expect(initial.pieces.length,150);e.undo();expect(e.scene.pieces.length,150);});
}
