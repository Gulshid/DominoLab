import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../domain/scene.dart';

class SceneCodec {
  static String encode(Scene scene)=>jsonEncode({'version':1,'scene':scene.toJson()});
  static Scene decode(String input) {
    if(input.length>250000) throw const FormatException('File too large');
    final root=jsonDecode(input);
    if(root is! Map || root['version']!=1 || root['scene'] is! Map) throw const FormatException('Unsupported scene version');
    final s=root['scene'] as Map;
    String str(dynamic v,int max){if(v is! String || v.trim().isEmpty || v.length>max)throw const FormatException('Invalid text');return v;}
    double numValue(dynamic v,double min,double max){if(v is! num || !v.isFinite || v<min || v>max)throw const FormatException('Invalid number');return v.toDouble();}
    final raw=s['pieces'];
    if(raw is! List || raw.length>150)throw const FormatException('Invalid piece count');
    final ids=<String>{};
    final pieces=<Piece>[];
    for(final p in raw){
      if(p is! Map || p['dimensions'] is! Map)throw const FormatException('Invalid piece');
      final id=str(p['id'],100),type=str(p['type'],20),d=p['dimensions'] as Map;
      if(!ids.add(id)||!['domino','ball','ramp','barrier'].contains(type))throw const FormatException('Invalid piece type or duplicate ID');
      final w=numValue(d['width'],.05,8),h=numValue(d['height'],.05,8);
      if(type=='ball' && (w-h).abs()>.001)throw const FormatException('Ball must be circular');
      pieces.add(Piece(id:id,type:type,material:str(p['material'],40),x:numValue(p['x'],-9,9),y:numValue(p['y'],-8,4),angle:numValue(p['angle'],-10000,10000),width:w,height:h));
    }
    return Scene(id:str(s['id'],100),name:str(s['name'],80),pieces:List.unmodifiable(pieces));
  }
}
class SceneStore {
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
