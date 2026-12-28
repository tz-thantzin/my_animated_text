import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// The order in which characters start moving.
enum TextAnimationDirection { leftToRight, rightToLeft }

/// Makes the characters jump one after another.
class BounceEffect extends CharacterEffect {
  final double jumpHeight;
  final TextAnimationDirection direction;

  const BounceEffect({
    this.jumpHeight = 12.0,
    this.direction = TextAnimationDirection.leftToRight,
    super.begin,
    super.end,
    super.curve = Curves.linear,
  });

  @override
  BounceEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return BounceEffect(
      jumpHeight: jumpHeight,
      direction: direction,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  @override
  Widget buildCharacter(Widget child, int index, int count, double progress) {
    final turn = direction == TextAnimationDirection.leftToRight
        ? index
        : count - 1 - index;
    final value = stagger(progress, turn, count);
    final height = value < 0.5
        ? Curves.easeOut.transform(value * 2)
        : 1 - Curves.easeIn.transform(value * 2 - 1);

    return Transform.translate(
      offset: Offset(0, -jumpHeight * height),
      child: child,
    );
  }
}
