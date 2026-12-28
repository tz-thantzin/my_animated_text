import '../effects/shadow_effect.dart';
import 'multi_animated_text.dart';

/// Grows a soft shadow below the text.
///
/// ```dart
/// ShadowText('Hello Flutter!', mode: AnimatedTextMode.reverseLoop)
/// ```
class ShadowText extends MultiAnimatedText {
  const ShadowText(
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
  }) : super(effects: const [ShadowEffect()]);
}
