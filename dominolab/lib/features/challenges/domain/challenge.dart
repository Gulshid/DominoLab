import '../../playground/domain/entities/scene.dart';
class Challenge {
  const Challenge(this.id,this.title,this.description,this.limit,this.x,this.y,{this.gap=false});
  final String id,title,description;
  final int limit;
  final double x,y;
  final bool gap;
  static const radius=.45;
  static const all=[
    Challenge('target','Reach the target','Build a reaction that touches the gold target.',150,6.8,3.1),
    Challenge('limited','Limited pieces','Reach the target with at most 5 pieces.',5,3.8,3.1),
    Challenge('gap','Cross the gap','Send a piece across the missing floor to the gold target.',12,5.5,3.1,gap:true),
  ];
  Scene get starter => Scene(id:id,name:title,pieces: [
    if(gap) ...[const Piece(id:'ramp_start',x:-4,y:.3,type:'ramp',width:4,height:.25,angle:.35),const Piece(id:'ball_start',x:-5.5,y:-.8,type:'ball',width:.8,height:.8)],
    if(!gap) Piece(id:'starter',x:-3,y:2.88),
  ]);
}
class ChallengeRun {
  ChallengeRun(this.challenge,this.pieceCount);
  final Challenge challenge;
  final int pieceCount;
  bool completed=false;
  bool armed=false;
  bool contact({required bool dynamicPiece}) {
    if(completed || !armed || !dynamicPiece || pieceCount>challenge.limit) return false;
    completed=true; return true;
  }
}
