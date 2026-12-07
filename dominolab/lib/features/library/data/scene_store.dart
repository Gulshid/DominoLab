import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../playground/domain/entities/scene.dart';

import 'scene_codec.dart';
export 'scene_codec.dart';
import '../domain/scene_repository.dart';

class SceneStore implements SceneRepository {
  SceneStore({Directory? directory}):_directory=directory;
  final Directory? _directory;
  Future<Directory> _dir() async {final d=_directory??Directory('${(await getApplicationDocumentsDirectory()).path}/dominolab_scenes');return d.create(recursive:true);}
  String _safe(String id){if(!RegExp(r'^[a-zA-Z0-9_-]{1,100}$').hasMatch(id))throw const FormatException('Invalid scene ID');return id;}
  Future<Scene> save(Scene scene,String name,{String? existingId}) async {
    final id=existingId??'scene_${DateTime.now().microsecondsSinceEpoch}';
    final saved=Scene(id:_safe(id),name:name.trim(),pieces:List.unmodifiable(scene.pieces));
    final data=SceneCodec.encode(saved);SceneCodec.decode(data);
    final dir=await _dir();final file=File('${dir.path}/$id.json');final temp=File('${file.path}.tmp');
    await temp.writeAsString(data,flush:true);await temp.rename(file.path);return saved;
  }
  Future<List<Scene>> list() async {final d=await _dir();final result=<Scene>[];await for(final f in d.list()){if(f is File && f.path.endsWith('.json')){try{if(await f.length()>250000)continue;result.add(SceneCodec.decode(await f.readAsString()));}on FormatException{continue;}}}result.sort((a,b)=>a.name.compareTo(b.name));return result;}
  Future<void> delete(String id) async {final d=await _dir();final f=File('${d.path}/${_safe(id)}.json');if(await f.exists())await f.delete();}
}
