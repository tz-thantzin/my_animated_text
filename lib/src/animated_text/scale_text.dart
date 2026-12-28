import '../effects/scale_effect.dart';
import 'multi_animated_text.dart';

/// Zooms text from [beginScale] to [endScale].
///
/// ```dart
/// ScaleText('Grow with style', beginScale: 0.5, endScale: 1.0)
/// ```
class ScaleText extends MultiAnimatedText {
  final double beginScale;
  final double endScale;

  ScaleText(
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
    this.beginScale = 0.2,
    this.endScale = 1.1,
  }) : super(
         effects: [ScaleEffect(beginScale: beginScale, endScale: endScale)],
       );
}
