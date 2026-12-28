import 'package:flutter/widgets.dart';

import '../effects/highlight_effect.dart';
import 'multi_animated_text.dart';

/// Sweeps a marker stroke behind the text, or an underline when [thickness] is
/// small.
///
/// ```dart
/// HighlightText('Read this first', color: Colors.amber)
/// HighlightText('Underlined', thickness: 0.1)
/// ```
class HighlightText extends MultiAnimatedText {
  final Color color;

  /// Share of the line height that is covered, measured from the bottom.
  final double thickness;

  HighlightText(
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
    this.color = const Color(0xFFFFEB3B),
    this.thickness = 1.0,
  }) : super(
         effects: [HighlightEffect(color: color, thickness: thickness)],
       );
}
