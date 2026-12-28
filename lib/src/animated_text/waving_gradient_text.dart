import 'package:flutter/widgets.dart';

import '../effects/waving_gradient_effect.dart';
import 'multi_animated_text.dart';

/// Lets a gradient flow through the text.
///
/// ```dart
/// WavingGradientText('Flutter rocks!', direction: WavingDirection.rightToLeft)
/// ```
class WavingGradientText extends MultiAnimatedText {
  /// Colors of the gradient. Needs at least two.
  final List<Color> colors;
  final WavingDirection direction;

  WavingGradientText(
    super.text, {
    super.key,
    super.style,
    super.textAlign,
    super.duration,
    super.mode,
    super.autoStart,
    super.startDelay,
    super.repeatCount,
    super.controller,
    super.onStarted,
    super.onCompleted,
    super.onRepeated,
    this.colors = defaultWavingColors,
    this.direction = WavingDirection.leftToRight,
  }) : super(
         effects: [WaveGradientEffect(direction: direction, colors: colors)],
       );
}
