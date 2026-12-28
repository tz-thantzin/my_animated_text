import 'package:flutter/widgets.dart';

import '../config/duration.dart';
import '../effects/shimmer_effect.dart';
import 'multi_animated_text.dart';

/// Moves a band of light across the text.
///
/// ```dart
/// ShimmerText('Shiny text', colors: [Colors.grey, Colors.white, Colors.grey])
/// ```
class ShimmerText extends MultiAnimatedText {
  /// Gradient of the band. Needs at least two colors.
  final List<Color> colors;

  ShimmerText(
    super.text, {
    super.key,
    super.style,
    super.textAlign,
    super.duration = duration3000,
    super.mode,
    super.autoStart,
    super.startDelay,
    super.repeatCount,
    super.controller,
    super.onStarted,
    super.onCompleted,
    super.onRepeated,
    this.colors = defaultShimmerColors,
  }) : super(effects: [ShimmerEffect(colors: colors)]);
}
