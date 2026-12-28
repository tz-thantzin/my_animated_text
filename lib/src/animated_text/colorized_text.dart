import 'package:flutter/widgets.dart';

import '../effects/colorized_effect.dart';
import 'multi_animated_text.dart';

/// Default set of colors used in [ColorizedText] animation
const List<Color> defaultColorizeColors = [
  Color(0xFF9C27B0),
  Color(0xFF2196F3),
  Color(0xFFFFEB3B),
  Color(0xFFF44336),
];

/// Cycles the text through a list of colors.
///
/// ```dart
/// ColorizedText('Flutter', colors: [Colors.red, Colors.amber, Colors.green])
/// ```
class ColorizedText extends MultiAnimatedText {
  ColorizedText(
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
    List<Color> colors = defaultColorizeColors,
  }) : super(effects: [ColorizeEffect(colors: colors)]);
}
