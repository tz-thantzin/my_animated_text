import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Direction in which the gradient waves across the text.
enum WavingDirection { leftToRight, rightToLeft }

/// Default gradient colors for the waving text animation.
const List<Color> defaultWavingColors = [
  Color(0xFF9C27B0),
  Color(0xFF2196F3),
  Color(0xFFFFEB3B),
  Color(0xFFF44336),
];

/// Lets a gradient flow through the text.
class WaveGradientEffect extends TextEffect {
  /// Colors of the gradient. Needs at least two.
  final List<Color> colors;
  final WavingDirection direction;

  const WaveGradientEffect({
    this.direction = WavingDirection.leftToRight,
    this.colors = defaultWavingColors,
    super.begin,
    super.end,
    super.curve,
  });

  @override
  EffectLayer get layer => EffectLayer.widget;

  @override
  WaveGradientEffect copyWithTiming({
    double? begin,
    double? end,
    Curve? curve,
  }) {
    return WaveGradientEffect(
      direction: direction,
      colors: colors,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  @override
  Widget build(
    BuildContext context,
    AnimationController controller,
    String text,
    TextStyle? style,
    Widget child,
  ) {
    assert(colors.length > 1, 'WaveGradientEffect needs at least two colors.');

    final animation = animationOf(controller);
    final sign = direction == WavingDirection.leftToRight ? 1 : -1;

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            colors: colors,
            tileMode: TileMode.mirror,
            transform: GradientTranslation(
              sign * animation.value * bounds.width,
            ),
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

/// Shifts a gradient horizontally by [translateX] pixels.
class GradientTranslation extends GradientTransform {
  final double translateX;

  const GradientTranslation(this.translateX);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(translateX, 0, 0);
  }
}
