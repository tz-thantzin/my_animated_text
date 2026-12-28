import '../effects/falling_effect.dart';
import 'multi_animated_text.dart';

/// Drops the characters into place one after another.
///
/// ```dart
/// FallingText('Hello Flutter!', duration: Duration(seconds: 2))
/// ```
class FallingText extends MultiAnimatedText {
  const FallingText(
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
  }) : super(effects: const [FallingEffect()]);
}
