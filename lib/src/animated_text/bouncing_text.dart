import '../effects/bouncing_effect.dart';
import 'multi_animated_text.dart';

/// Makes the characters jump one after another.
///
/// ```dart
/// BouncingText(
///   'Hello Flutter!',
///   jumpHeight: 16,
///   direction: TextAnimationDirection.rightToLeft,
/// )
/// ```
class BouncingText extends MultiAnimatedText {
  BouncingText(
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
    double jumpHeight = 12.0,
    TextAnimationDirection direction = TextAnimationDirection.leftToRight,
  }) : super(
         effects: [BounceEffect(jumpHeight: jumpHeight, direction: direction)],
       );
}
