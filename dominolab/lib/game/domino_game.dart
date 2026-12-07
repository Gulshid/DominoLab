import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import '../domain/scene.dart';
import 'fixed_step.dart';

class DominoGame extends Forge2DGame {
  DominoGame(this.scene) : super(gravity: Vector2(0, 9.81), zoom: 20);
  final Scene scene;
  final FixedStep _clock = FixedStep();
  bool playing = false;
  bool triggered = false;
  @override
  Color backgroundColor() => const Color(0xFF14232C);
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.position = Vector2(0, 1);
    await world.add(Floor());
    for (var i = 0; i < scene.pieces.length; i++) {
      await world.add(Domino(scene.pieces[i], this, i));
    }
  }
  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    camera.viewfinder.zoom = (size.x / 19).clamp(1.0, 40.0).toDouble();
  }
  @override
  void update(double dt) {
    // Maintain component lifecycle even in edit mode; zero time does not advance physics.
    if (!playing) { super.update(0); return; }
    _clock.advance(dt, (step) => super.update(step));
  }
  void setPlaying(bool value) { playing = value; _clock.reset(); }
}
class Floor extends BodyComponent {
  @override
  Body createBody() {
    paint = Paint()..color = const Color(0xFF52727B);
    final shape = PolygonShape()..setAsBoxXY(9, .22);
    return world.createBody(BodyDef(position: Vector2(0, Scene.floorY + .22)))
      ..createFixture(FixtureDef(shape, friction: .85));
  }
}
class Domino extends BodyComponent with TapCallbacks {
  Domino(this.piece, this.lab, this.index);
  final Piece piece;
  final DominoGame lab;
  final int index;
  @override
  Body createBody() {
    paint = Paint()..color = index == 0 ? const Color(0xFFFFBC66) : const Color(0xFF36D9B6);
    final shape = PolygonShape()..setAsBoxXY(piece.width / 2, piece.height / 2);
    return world.createBody(BodyDef(type: BodyType.dynamic, position: Vector2(piece.x, piece.y), angle: piece.angle))
      ..createFixture(FixtureDef(shape, density: 1.2, friction: .65, restitution: .03));
  }
  @override
  void onTapDown(TapDownEvent event) {
    if (!lab.playing || lab.triggered || index != 0) return;
    lab.triggered = true;
    body.applyLinearImpulse(Vector2(2.0, 0), point: body.position + Vector2(0, -piece.height * .45));
  }
}
