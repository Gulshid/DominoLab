import 'dart:math' as math;
import '../entities/scene.dart';

class SceneEditor {
  SceneEditor(Scene scene) : _scene = scene;
  Scene _scene;
  Scene get scene => _scene;
  final _undo = <Scene>[];
  final _redo = <Scene>[];
  int _serial = 0;
  String? selected;
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  Piece? get selection {
    for (final p in scene.pieces) { if (p.id == selected) return p; }
    return null;
  }
  void replace(Scene next) {
    _undo.add(_scene); _redo.clear(); _scene = next; selected = null;
  }
  void undo() { if (!canUndo) return; _redo.add(_scene); _scene = _undo.removeLast(); selected = null; }
  void redo() { if (!canRedo) return; _undo.add(_scene); _scene = _redo.removeLast(); selected = null; }
  void _commit(List<Piece> pieces) => replace(Scene(id: scene.id, name: scene.name, pieces: List.unmodifiable(pieces)));
  static double snap(double n) => (n * 4).round() / 4;
  String _id() { String id; do { id = 'piece_${_serial++}'; } while (scene.pieces.any((p) => p.id == id)); return id; }
  Piece preview(String type, double x, double y) {
    final (w,h,a) = switch(type) { 'ball' => (.8,.8,0.0), 'ramp' => (3.0,.25,.35), 'barrier' => (.4,2.0,0.0), _ => (.36,2.2,0.0) };
    final ex = (math.cos(a).abs()*w + math.sin(a).abs()*h)/2;
    final ey = (math.sin(a).abs()*w + math.cos(a).abs()*h)/2;
    return Piece(id: '', type: type, x: snap(x).clamp(-9+ex,9-ex).toDouble(), y: snap(y).clamp(-8.0,Scene.floorY-ey-.01).toDouble(), width:w,height:h,angle:a);
  }
  Piece copy(Piece p, {String? id,double? x,double? y,double? angle}) => Piece(id:id??p.id,type:p.type,material:p.material,x:x??p.x,y:y??p.y,angle:angle??p.angle,width:p.width,height:p.height);
  void add(String type,double x,double y) {
    if (scene.pieces.length >= 150) return;
    final p = copy(preview(type,x,y),id:_id()); _commit([...scene.pieces,p]); selected=p.id;
  }
  void line(double x,double y,double endX) {
    final count = ((endX-x).abs()/1.35).floor()+1;
    final pieces = [...scene.pieces];
    for(var i=0;i<count && pieces.length<150;i++) {
      final start=preview('domino',x,y);
      final px=start.x+i*1.35*(endX>=x?1:-1);
      if(px < -8.82 || px > 8.82) break;
      final p=copy(start,x:px,id:_id());
      if (!pieces.any((q)=>(q.x-p.x).abs()<.3 && (q.y-p.y).abs()<.3)) pieces.add(p);
    }
    if(pieces.length!=scene.pieces.length) _commit(pieces);
  }
  void selectAt(double x,double y) {
    selected=null;
    for(final p in scene.pieces.reversed) {
      final dx=x-p.x,dy=y-p.y,c=math.cos(p.angle),s=math.sin(p.angle);
      if ((dx*c+dy*s).abs()<=p.width/2+.15 && (-dx*s+dy*c).abs()<=p.height/2+.15) {selected=p.id;break;}
    }
  }
  void delete() { final p=selection;if(p!=null) _commit(scene.pieces.where((q)=>q.id!=p.id).toList()); }
  void duplicate() { final p=selection;if(p==null||scene.pieces.length>=150)return; final q=copy(p,id:_id(),x:(p.x+1).clamp(-8.0,8.0).toDouble());_commit([...scene.pieces,q]);selected=q.id; }
  void rotate() { final p=selection;if(p==null)return;final a=p.angle+math.pi/12;final ey=(math.sin(a).abs()*p.width+math.cos(a).abs()*p.height)/2; final ex=(math.cos(a).abs()*p.width+math.sin(a).abs()*p.height)/2;_commit(scene.pieces.map((q)=>q.id==p.id?copy(p,angle:a,x:p.x.clamp(-9+ex,9-ex).toDouble(),y:math.min(p.y,Scene.floorY-ey-.01)):q).toList());selected=p.id; }
}
