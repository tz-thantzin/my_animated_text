import '../effects/rotation_effect.dart';
import 'multi_animated_text.dart';

/// Rotates text around its center.
///
/// Swings gently by default. Use [RotationDirection.custom] with
/// [rotationDegrees] to stop at a specific angle.
///
/// ```dart
/// RotationText(
///   'Quarter turn',
///   rotationDirection: RotationDirection.custom,
///   rotationDegrees: 90,
/// )
/// ```
class RotationText extends MultiAnimatedText {
  final RotationDirection rotationDirection;

  /// End angle for [RotationDirection.custom], at most 360.
  final double? rotationDegrees;

  RotationText(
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
    this.rotationDirection = RotationDirection.swing,
    this.rotationDegrees,
  }) : assert(
         rotationDegrees == null || rotationDegrees <= 360,
         'rotationDegrees cannot exceed 360',
       ),
       super(
         effects: [
           RotationEffect(
             rotationDirection: rotationDirection,
             rotationDegrees: rotationDegrees,
           ),
         ],
       );
}
