import '../effects/marquee_effect.dart';
import 'multi_animated_text.dart';

/// Scrolls text horizontally in an endless line.
///
/// The text moves [MarqueeEffect.speed] pixels per second, whatever the
/// duration. Negative speeds scroll to the right.
///
/// ```dart
/// MarqueeText('Breaking news from the widget tree', speed: 80)
/// ```
class MarqueeText extends MultiAnimatedText {
  MarqueeText(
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
    double speed = 50.0,
    double spacing = 50.0,
  }) : super(
         effects: [MarqueeEffect(speed: speed, spacing: spacing)],
       );
}
