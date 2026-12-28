import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Moves the characters up and down in a sine wave.
class WaveMotionEffect extends CharacterEffect {
  /// How far a character travels from its resting position.
  final double amplitude;

  const WaveMotionEffect({
    this.amplitude = 5.0,
    super.begin,
    super.end,
    super.curve,
  });

  @override
  WaveMotionEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return WaveMotionEffect(
      amplitude: amplitude,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  @override
  Widget buildCharacter(Widget child, int index, int count, double progress) {
    final offsetY = amplitude * math.sin(progress * 2 * math.pi + index);

    return Transform.translate(offset: Offset(0, -offsetY), child: child);
  }
}
