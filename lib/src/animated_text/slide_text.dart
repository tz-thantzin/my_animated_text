import '../effects/slide_effect.dart';
import 'multi_animated_text.dart';

/// Slides text into place while fading it in.
///
/// ```dart
/// SlideText('Hello world', direction: SlideDirection.bottomToTop)
/// ```
class SlideText extends MultiAnimatedText {
  final SlideDirection direction;

  SlideText(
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
    this.direction = SlideDirection.leftToRight,
  }) : super(effects: [SlideEffect(direction: direction)]);
}
