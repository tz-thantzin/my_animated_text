import '../effects/pop_effect.dart';
import 'multi_animated_text.dart';

/// Pops the characters in one after another.
///
/// ```dart
/// PopText('Surprise!', overlap: 0.5, mode: AnimatedTextMode.forward)
/// ```
class PopText extends MultiAnimatedText {
  PopText(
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
    double beginScale = 0.0,
    double overlap = 0.7,
  }) : super(
         effects: [PopEffect(beginScale: beginScale, overlap: overlap)],
       );
}
