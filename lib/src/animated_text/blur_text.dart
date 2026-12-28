import '../effects/blur_effect.dart';
import 'multi_animated_text.dart';

/// Brings text into focus.
///
/// ```dart
/// BlurText('Coming into focus', beginSigma: 18)
/// ```
class BlurText extends MultiAnimatedText {
  final double beginSigma;
  final double endSigma;

  BlurText(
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
    this.beginSigma = 14.0,
    this.endSigma = 0.0,
  }) : super(
         effects: [BlurEffect(beginSigma: beginSigma, endSigma: endSigma)],
       );
}
