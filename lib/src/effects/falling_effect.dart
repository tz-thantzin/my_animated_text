import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Drops the characters into place one after another.
class FallingEffect extends CharacterEffect {
  final double fallHeight;

  const FallingEffect({
    this.fallHeight = 35.0,
    super.begin,
    super.end,
    super.curve = Curves.linear,
  });

  @override
  FallingEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return FallingEffect(
      fallHeight: fallHeight,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  @override
  Widget buildCharacter(Widget child, int index, int count, double progress) {
    final landed = Curves.bounceOut.transform(stagger(progress, index, count));

    return Transform.translate(
      offset: Offset(0, -fallHeight * (1 - landed)),
      child: child,
    );
  }
}
