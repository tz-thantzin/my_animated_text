import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Reveals the text one character at a time.
class TypewriterEffect extends TextEffect {
  /// Drawn behind the last typed character, for example `'|'`.
  ///
  /// It blinks while the effect runs and goes away once the text is complete.
  final String? cursor;

  /// How often the [cursor] blinks per second.
  final double cursorBlinksPerSecond;

  const TypewriterEffect({
    this.cursor,
    this.cursorBlinksPerSecond = 2,
    super.begin,
    super.end,
    super.curve = Curves.linear,
  }) : assert(cursorBlinksPerSecond > 0);

  @override
  EffectLayer get layer => EffectLayer.character;

  @override
  TypewriterEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return TypewriterEffect(
      cursor: cursor,
      cursorBlinksPerSecond: cursorBlinksPerSecond,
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
    final animation = animationOf(controller);
    final characters = text.characters;
    final length = characters.length;
    final blinks = windowSecondsOf(controller) * cursorBlinksPerSecond;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final progress = animation.value.clamp(0.0, 1.0);
        final typed = characters.take((length * progress).floor());
        if (cursor == null || progress == 1.0) return Text('$typed');

        // Hide the cursor instead of removing it so the text does not shift.
        final isVisible = (progress * blinks) % 1.0 < 0.5;
        return Text.rich(
          TextSpan(
            text: '$typed',
            children: [
              TextSpan(
                text: cursor,
                style: isVisible
                    ? null
                    : const TextStyle(color: Color(0x00000000)),
              ),
            ],
          ),
        );
      },
    );
  }
}
