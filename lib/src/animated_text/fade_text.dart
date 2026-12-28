import '../../animated_text_base.dart';
import '../effects/fade_effect.dart';
import 'multi_animated_text.dart';

/// Fades text in.
///
/// Use [AnimatedTextMode.reverseLoop] to fade in and out again.
///
/// ```dart
/// FadeText('Hello Flutter!', mode: AnimatedTextMode.reverseLoop)
/// ```
class FadeText extends MultiAnimatedText {
  const FadeText(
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
  }) : super(effects: const [FadeEffect()]);
}
