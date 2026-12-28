import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Cycles the text color through [colors].
class ColorizeEffect extends TextEffect {
  final List<Color> colors;

  const ColorizeEffect({
    this.colors = const [
      Color(0xFFF44336),
      Color(0xFF2196F3),
      Color(0xFF4CAF50),
      Color(0xFFFF9800),
    ],
    super.begin,
    super.end,
    super.curve,
  });

  @override
  EffectLayer get layer => EffectLayer.widget;

  @override
  ColorizeEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return ColorizeEffect(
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
    if (colors.isEmpty) return child;

    final animation = animationOf(controller);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final position = (animation.value * colors.length) % colors.length;
        final index = position.floor();
        final color = Color.lerp(
          colors[index],
          colors[(index + 1) % colors.length],
          position - index,
        );

        return DefaultTextStyle.merge(
          style: TextStyle(color: color),
          child: child,
        );
      },
    );
  }
}
