class FixedStep {
  static const double step = 1 / 120;
  double _accumulator = 0;
  void advance(double dt, void Function(double) tick) {
    if (!dt.isFinite || dt <= 0) return;
    _accumulator += dt.clamp(0.0, .1).toDouble();
    while (_accumulator >= step) {
      tick(step);
      _accumulator -= step;
    }
  }
  void reset() => _accumulator = 0;
}
