import '../config/duration.dart';
import '../effects/typewriter_effect.dart';
import 'multi_animated_text.dart';

/// Reveals text one character at a time.
///
/// [duration] covers the whole text, not a single character.
///
/// ```dart
/// TypewriterText('Hello, world!', cursor: '|', mode: AnimatedTextMode.forward)
/// ```
class TypewriterText extends MultiAnimatedText {
  TypewriterText(
    super.text, {
    super.key,
    super.style,
    super.textAlign,
    super.duration = duration3000,
    super.mode,
    super.autoStart,
    super.startDelay,
    super.repeatCount,
    super.controller,
    super.onStarted,
    super.onCompleted,
    super.onRepeated,
    String? cursor,
  }) : super(effects: [TypewriterEffect(cursor: cursor)]);
}
