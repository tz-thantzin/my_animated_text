import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../effects/flip_effect.dart';
import 'multi_animated_text.dart';

/// Reveals text by turning it like a card.
///
/// ```dart
/// FlipText('Flip to reveal', axis: FlipAxis.horizontal)
/// ```
class FlipText extends MultiAnimatedText {
  final FlipAxis axis;
  final double beginAngle;
  final double endAngle;
  final Alignment alignment;
  final double perspective;
  final bool fade;

  FlipText(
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
    this.axis = FlipAxis.vertical,
    this.beginAngle = math.pi / 2,
    this.endAngle = 0.0,
    this.alignment = Alignment.center,
    this.perspective = 0.0018,
    this.fade = true,
  }) : super(
         effects: [
           FlipEffect(
             axis: axis,
             beginAngle: beginAngle,
             endAngle: endAngle,
             alignment: alignment,
             perspective: perspective,
             fade: fade,
           ),
         ],
       );
}
