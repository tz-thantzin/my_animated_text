import '../effects/wave_motion_effect.dart';
import 'multi_animated_text.dart';

/// Moves the characters up and down in a sine wave.
///
/// ```dart
/// WaveMotionText('Waving text!', amplitude: 8)
/// ```
class WaveMotionText extends MultiAnimatedText {
  WaveMotionText(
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
    double amplitude = 5.0,
  }) : super(effects: [WaveMotionEffect(amplitude: amplitude)]);
}
