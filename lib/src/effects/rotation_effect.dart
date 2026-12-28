import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

enum RotationDirection { swing, clockwise, anticlockwise, custom }

/// Rotates the text around its center.
class RotationEffect extends TextEffect {
  final RotationDirection rotationDirection;

  /// End angle for [RotationDirection.custom], 180 if left out.
  final double? rotationDegrees;

  static const _swingAngle = 0.2;

  const RotationEffect({
    this.rotationDirection = RotationDirection.swing,
    this.rotationDegrees,
    super.begin,
    super.end,
    super.curve = Curves.easeInOut,
  });

  @override
  EffectLayer get layer => EffectLayer.widget;

  @override
  RotationEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return RotationEffect(
      rotationDirection: rotationDirection,
      rotationDegrees: rotationDegrees,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  double get _startAngle =>
      rotationDirection == RotationDirection.swing ? -_swingAngle : 0.0;

  double get _endAngle => switch (rotationDirection) {
    RotationDirection.swing => _swingAngle,
    RotationDirection.clockwise => 2 * math.pi,
    RotationDirection.anticlockwise => -2 * math.pi,
    RotationDirection.custom =>
      (rotationDegrees ?? 180).clamp(0.0, 360.0) * math.pi / 180,
  };

  @override
  Widget build(
    BuildContext context,
    AnimationController controller,
    String text,
    TextStyle? style,
    Widget child,
  ) {
    final angle = animationOf(
      controller,
    ).drive(Tween(begin: _startAngle, end: _endAngle));

    return AnimatedBuilder(
      animation: angle,
      child: child,
      builder: (context, child) {
        return Transform.rotate(angle: angle.value, child: child);
      },
    );
  }
}
