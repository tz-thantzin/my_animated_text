import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Scales the characters up one after another with a small overshoot.
class PopEffect extends CharacterEffect {
  /// Scale of a character before its turn. At 0 it is not visible yet.
  final double beginScale;

  /// How much neighbouring characters animate together, from 0 (strictly one by
  /// one) up to, but not including, 1.
  final double overlap;

  const PopEffect({
    this.beginScale = 0.0,
    this.overlap = 0.7,
    super.begin,
    super.end,
    super.curve,
  }) : assert(beginScale >= 0.0),
       assert(overlap >= 0.0 && overlap < 1.0);

  @override
  PopEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return PopEffect(
      beginScale: beginScale,
      overlap: overlap,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  @override
  Widget buildCharacter(Widget child, int index, int count, double progress) {
    final value = Curves.easeOutBack.transform(
      stagger(progress, index, count, overlap: overlap),
    );

    return Transform.scale(
      scale: beginScale + (1 - beginScale) * value,
      child: child,
    );
  }
}
