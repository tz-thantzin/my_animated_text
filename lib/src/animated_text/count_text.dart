import '../../animated_text_base.dart';
import '../effects/count_effect.dart';
import 'multi_animated_text.dart';

/// Counts from one number to another.
///
/// ```dart
/// CountText(to: 1280)
/// CountText(from: 100, to: 74.5, formatter: (v) => '${v.toStringAsFixed(1)}%')
/// ```
class CountText extends MultiAnimatedText {
  final num from;
  final num to;

  CountText({
    super.key,
    this.from = 0,
    required this.to,
    CountFormatter formatter = CountEffect.formatWholeNumber,
    super.style,
    super.textAlign,
    super.duration,
    super.mode = AnimatedTextMode.forward,
    super.autoStart,
    super.startDelay,
    super.repeatCount,
    super.controller,
    super.onStarted,
    super.onCompleted,
    super.onRepeated,
  }) : super(
         formatter(to),
         effects: [CountEffect(from: from, to: to, formatter: formatter)],
       );
}
