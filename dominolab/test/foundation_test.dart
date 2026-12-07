

import 'package:dominolab/features/playground/domain/entities/scene.dart';
import 'package:dominolab/features/playground/engine/fixed_step.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('demo has ten evenly spaced pieces', () {
    final scene = Scene.demo();
    expect(scene.pieces.length, 10);
    expect(scene.pieces[1].x - scene.pieces[0].x, closeTo(1.35, .00001));
    expect(Scene.empty.pieces, isEmpty);
  });
  test('fixed clock uses constant increments', () {
    final clock = FixedStep();
    final steps = <double>[];
    clock.advance(1 / 60, steps.add);
    expect(steps, [FixedStep.step, FixedStep.step]);
    clock.advance(double.nan, steps.add);
    expect(steps.length, 2);
  });
}
