import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import '../domain/entities/scene.dart';
import '../../challenges/domain/challenge.dart';
import 'fixed_step.dart';

class DominoGame extends Forge2DGame {
  DominoGame(this.scene, {this.challenge, this.onSuccess}) : super(gravity: Vector2(0, 9.81), zoom: 20);
  final Scene scene;
  final Challenge? challenge;
  final VoidCallback? onSuccess;
  late final ChallengeRun? run = challenge == null ? null : ChallengeRun(challenge!, scene.pieces.length);
  void hitTarget() { if (playing && (run?.contact(dynamicPiece: true) ?? false)) onSuccess?.call(); }
  final FixedStep _clock = FixedStep();
  bool playing = false;
  bool triggered = false;
  @override
  Color backgroundColor() => const Color(0xFF131D18);
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.position = Vector2(0, -2);
    if(challenge?.gap == true) {
      await world.add(Floor(x:-5.5,halfWidth:3.5));
      await world.add(Floor(x:5.5,halfWidth:3.5));
    } else { await world.add(Floor()); }
    if(challenge != null) await world.add(Target(challenge!,this));
    for (var i = 0; i < scene.pieces.length; i++) {
      await world.add(Domino(scene.pieces[i], this, i));
    }
  }
  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    camera.viewfinder.zoom = (size.x / 19 < size.y / 13 ? size.x / 19 : size.y / 13).clamp(1.0, 40.0).toDouble();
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
  Floor({this.x=0,this.halfWidth=9});
  final double x,halfWidth;
  @override
  Body createBody() {
    paint = Paint()..color = const Color(0xFF546B58);
    final shape = PolygonShape()..setAsBoxXY(halfWidth, .22);
    return world.createBody(BodyDef(position: Vector2(x, Scene.floorY + .22)))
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
    paint = Paint()..color = switch (piece.type) { 'ball' => const Color(0xFFFFBC66), 'ramp' => const Color(0xFF8798FF), 'barrier' => const Color(0xFFB0BEC5), _ => index == 0 ? const Color(0xFFFFBC66) : const Color(0xFFB9F36A) };
    final Shape shape = piece.type == 'ball'
        ? (CircleShape()..radius = piece.width / 2)
        : (PolygonShape()..setAsBoxXY(piece.width / 2, piece.height / 2));
    return world.createBody(BodyDef(userData: this, type: (piece.type == 'ramp' || piece.type == 'barrier') ? BodyType.static : BodyType.dynamic, position: Vector2(piece.x, piece.y), angle: piece.angle))
      ..createFixture(FixtureDef(shape, density: 1.2, friction: .65, restitution: piece.type == 'ball' ? .25 : .03));
  }
  @override
  void onTapDown(TapDownEvent event) {
    if (!lab.playing || piece.type == 'ramp' || piece.type == 'barrier') return;
    lab.triggered = true;
    lab.run?.armed = true;
    body.applyLinearImpulse(Vector2(2.0, 0), point: body.position + Vector2(0, -piece.height * .45));
  }
}

class Target extends BodyComponent with ContactCallbacks {
  Target(this.challenge,this.lab);
  final Challenge challenge;
  final DominoGame lab;
  @override
  Body createBody(){
    paint=Paint()..color=const Color(0xFFFFD166);
    final shape=CircleShape()..radius=Challenge.radius;
    return world.createBody(BodyDef(position:Vector2(challenge.x,challenge.y),userData:this))
      ..createFixture(FixtureDef(shape,isSensor:true));
  }
  @override
  void beginContact(Object other, Contact contact){
    if(other is Domino && (other.piece.type=='domino'||other.piece.type=='ball'))lab.hitTarget();
  }
}
