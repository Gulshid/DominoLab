class Piece {
  const Piece({required this.id, required this.x, required this.y, this.angle = 0, this.width = .36, this.height = 2.2, this.type = 'domino', this.material = 'wood'});
  final String id, type, material;
  final double x, y, angle, width, height;
  Map<String, Object> toJson() => {'id': id, 'type': type, 'x': x, 'y': y, 'angle': angle, 'dimensions': {'width': width, 'height': height}, 'material': material};
}
class Scene {
  const Scene({required this.id, required this.name, required this.pieces});
  final String id, name;
  final List<Piece> pieces;
  static const double floorY = 4;
  static const empty = Scene(id: 'empty', name: 'Empty playground', pieces: []);
  factory Scene.demo() => Scene(id: 'demo', name: 'First chain reaction', pieces: List.unmodifiable(List.generate(10, (i) => Piece(id: 'd$i', x: -6.3 + i * 1.35, y: floorY - 1.1 - .02))));
  Map<String, Object> toJson() => {'id': id, 'name': name, 'pieces': pieces.map((p) => p.toJson()).toList(), 'boundaries': {'floorY': floorY, 'width': 18}};
}
