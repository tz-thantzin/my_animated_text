import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Default shimmer gradient colors (gray to near-white and back).
const List<Color> defaultShimmerColors = [
  Color(0xFF9E9E9E),
  Color(0xFFF4F4F4),
  Color(0xFF9E9E9E),
];

/// Moves a band of light across the text.
class ShimmerEffect extends TextEffect {
  /// Gradient of the band. Needs at least two colors.
  final List<Color> colors;

  const ShimmerEffect({
    this.colors = defaultShimmerColors,
    super.begin,
    super.end,
    super.curve,
  });

  @override
  EffectLayer get layer => EffectLayer.widget;

  @override
  ShimmerEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return ShimmerEffect(
      colors: colors,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  /// Spreads the colors evenly over the middle of the gradient.
  List<double> get _stops {
    const start = 0.3;
    const width = 0.4;
    return [
      for (var index = 0; index < colors.length; index++)
        start + width * index / (colors.length - 1),
    ];
  }

  @override
  Widget build(
    BuildContext context,
    AnimationController controller,
    String text,
    TextStyle? style,
    Widget child,
  ) {
    assert(colors.length > 1, 'ShimmerEffect needs at least two colors.');

    final animation = animationOf(controller);
    final stops = _stops;

    return AnimatedBuilder(
      animation: animation,
      // The mask keeps the alpha of the text, so draw it fully opaque.
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Color(0xFFFFFFFF)),
        child: child,
      ),
      builder: (context, child) {
        final x = 3.0 * animation.value - 1.5;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: LinearGradient(
            colors: colors,
            stops: stops,
            begin: Alignment(x, 0),
            end: Alignment(x + 1.0, 0),
          ).createShader,
          child: child,
        );
      },
    );
  }
}
