/// Loop type for LinearAnimation.
enum LoopType {
  oneShot(0),
  loop(1),
  pingPong(2);

  const LoopType(this.value);
  final int value;
}

/// Keyframe interpolation type.
enum InterpolationType {
  hold(0),
  linear(1),
  cubic(2);

  const InterpolationType(this.value);
  final int value;
}

/// Stroke cap style.
enum StrokeCap {
  butt(0),
  round(1),
  square(2);

  const StrokeCap(this.value);
  final int value;
}

/// Stroke join style.
enum StrokeJoin {
  miter(0),
  round(1),
  bevel(2);

  const StrokeJoin(this.value);
  final int value;
}

/// Fill rule.
enum FillRule {
  nonZero(0),
  evenOdd(1);

  const FillRule(this.value);
  final int value;
}

/// Trim path mode.
enum TrimMode {
  simultaneously(1),
  sequentially(2);

  const TrimMode(this.value);
  final int value;
}

/// State machine transition condition operator.
enum ConditionOp {
  equal(0),
  notEqual(1),
  lessThan(2),
  lessThanOrEqual(3),
  greaterThan(4),
  greaterThanOrEqual(5);

  const ConditionOp(this.value);
  final int value;
}

/// Blend mode for layers/shapes.
enum RiveBlendMode {
  srcOver(3),
  screen(14),
  overlay(15),
  darken(16),
  lighten(17),
  colorDodge(18),
  colorBurn(19),
  hardLight(20),
  softLight(21),
  difference(22),
  exclusion(23),
  multiply(24),
  hue(25),
  saturation(26),
  color(27),
  luminosity(28);

  const RiveBlendMode(this.value);
  final int value;
}
