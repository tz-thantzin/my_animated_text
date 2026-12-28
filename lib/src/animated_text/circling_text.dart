import '../config/duration.dart';
import '../effects/circling_effect.dart';
import 'multi_animated_text.dart';

/// Lays text out on a circle and keeps it turning.
///
/// The radius follows from the length of the text. End the text with a space or
/// a separator to leave a gap where it meets its own beginning.
///
/// ```dart
/// CirclingText('Around the world • ', direction: CirclingDirection.clockwise)
/// ```
class CirclingText extends MultiAnimatedText {
  CirclingText(
    super.text, {
    super.key,
    super.style,
    super.textAlign,
    super.duration = duration10000,
    super.mode,
    super.autoStart,
    super.startDelay,
    super.repeatCount,
    super.controller,
    super.onStarted,
    super.onCompleted,
    super.onRepeated,
    double minLetterPadding = 2.0,
    CirclingDirection direction = CirclingDirection.anticlockwise,
  }) : super(
         effects: [
           CirclingEffect(
             direction: direction,
             minLetterPadding: minLetterPadding,
           ),
         ],
       );
}
