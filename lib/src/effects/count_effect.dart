import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Turns a counter value into the text to display.
typedef CountFormatter = String Function(num value);

/// Replaces the text with a number running from [from] to [to].
class CountEffect extends TextEffect {
  final num from;
  final num to;

  /// Formats each intermediate value. Shows whole numbers by default.
  final CountFormatter formatter;

  const CountEffect({
    this.from = 0,
    required this.to,
    this.formatter = formatWholeNumber,
    super.begin,
    super.end,
    super.curve = Curves.easeOut,
  });

  static String formatWholeNumber(num value) => value.round().toString();

  @override
  EffectLayer get layer => EffectLayer.character;

  @override
  CountEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return CountEffect(
      from: from,
      to: to,
      formatter: formatter,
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
    final animation = animationOf(controller);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Text(formatter(from + (to - from) * animation.value));
      },
    );
  }
}
