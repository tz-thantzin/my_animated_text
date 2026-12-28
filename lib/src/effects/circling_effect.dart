import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

enum CirclingDirection { clockwise, anticlockwise }

/// Lays the text out on a circle and rotates it once per run.
///
/// The radius follows from the length of the text.
class CirclingEffect extends TextEffect {
  final CirclingDirection direction;
  final double minLetterPadding;

  const CirclingEffect({
    this.direction = CirclingDirection.anticlockwise,
    this.minLetterPadding = 2.0,
    super.begin,
    super.end,
    super.curve,
  });

  @override
  EffectLayer get layer => EffectLayer.layout;

  @override
  CirclingEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return CirclingEffect(
      direction: direction,
      minLetterPadding: minLetterPadding,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  @override
  Widget build(
    BuildContext context,
    AnimationController controller,
    String text,
    TextStyle? style,
    Widget child,
  ) {
    final characters = text.characters.toList();
    final arcs = [
      for (final character in characters)
        measureText(context, character, style).width + minLetterPadding,
    ];
    final circumference = arcs.fold(0.0, (sum, arc) => sum + arc);
    final radius = circumference / (2 * math.pi);
    final lineHeight = measureText(context, text, style).height;

    final letters = <Widget>[];
    // Angles are measured from the top, so the text starts at nine o'clock.
    var arcAngle = -math.pi / 2;
    for (final (index, character) in characters.indexed) {
      final halfArc = arcs[index] / radius / 2;
      final angle = arcAngle + halfArc;
      arcAngle = angle + halfArc;

      // Push the letter up to the top of the circle, then turn it into place.
      letters.add(
        Transform.rotate(
          angle: angle,
          child: Transform.translate(
            offset: Offset(0, -radius),
            child: Text(character),
          ),
        ),
      );
    }

    final turns = direction == CirclingDirection.clockwise ? 1.0 : -1.0;
    return ClipRect(
      child: SizedBox.square(
        dimension: (radius + lineHeight) * 2,
        child: RotationTransition(
          turns: animationOf(controller).drive(Tween(begin: 0.0, end: turns)),
          child: Stack(alignment: Alignment.center, children: letters),
        ),
      ),
    );
  }
}
