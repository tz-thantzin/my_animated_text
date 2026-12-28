import '../effects/shake_effect.dart';
import 'multi_animated_text.dart';

/// Shakes text to draw attention, for example to a failed input.
///
/// ```dart
/// ShakeText('Wrong password', mode: AnimatedTextMode.forward)
/// ```
class ShakeText extends MultiAnimatedText {
  final ShakeAxis axis;
  final double distance;
  final int shakes;
  final double damping;

  ShakeText(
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
    this.axis = ShakeAxis.horizontal,
    this.distance = 12.0,
    this.shakes = 4,
    this.damping = 0.85,
  }) : super(
         effects: [
           ShakeEffect(
             axis: axis,
             distance: distance,
             shakes: shakes,
             damping: damping,
           ),
         ],
       );
}
