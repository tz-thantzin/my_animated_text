import 'package:flutter/widgets.dart';

/// Where an effect sits in the stack. Layers are applied in declaration order,
/// so widget effects always wrap whatever the inner layers produced.
enum EffectLayer {
  /// Builds the text itself, usually one character at a time.
  character,

  /// Arranges the text, such as scrolling it or bending it into a circle.
  layout,

  /// Decorates the finished text with opacity, transforms, shaders and so on.
  widget,
}

/// A single animation that can be stacked in a `MultiAnimatedText`.
///
/// [begin] and [end] are fractions of the whole animation, which lets several
/// effects share one controller and still run at different times.
///
/// Extend this class to write a custom effect, or [CharacterEffect] when the
/// effect moves characters individually.
abstract class TextEffect {
  final double begin;
  final double end;
  final Curve curve;

  const TextEffect({
    this.begin = 0.0,
    this.end = 1.0,
    this.curve = Curves.linear,
  }) : assert(begin >= 0.0 && begin <= 1.0),
       assert(end >= 0.0 && end <= 1.0),
       assert(begin < end);

  EffectLayer get layer;

  /// Progress of this effect within its [begin]–[end] window.
  ///
  /// Curves such as [Curves.easeOutBack] can push the value outside 0–1.
  @protected
  Animation<double> animationOf(AnimationController controller) {
    // Not a CurvedAnimation: that one registers a status listener on the
    // controller and would have to be disposed after every rebuild.
    return controller.drive(
      CurveTween(curve: Interval(begin, end, curve: curve)),
    );
  }

  /// Length of the [begin]–[end] window in seconds.
  @protected
  double windowSecondsOf(AnimationController controller) {
    final duration = controller.duration ?? const Duration(seconds: 2);
    return duration.inMicroseconds /
        Duration.microsecondsPerSecond *
        (end - begin);
  }

  /// Size of [text] on a single line, as a [Text] below [context] would draw it.
  @protected
  Size measureText(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  /// Returns the same effect moved to another window or curve.
  TextEffect copyWithTiming({double? begin, double? end, Curve? curve});

  /// Wraps or replaces [child], the output of the effects applied so far.
  ///
  /// [style] is already the ambient [DefaultTextStyle] of the result, so new
  /// [Text] widgets can leave it out and pick up colors set by outer effects.
  Widget build(
    BuildContext context,
    AnimationController controller,
    String text,
    TextStyle? style,
    Widget child,
  );
}

/// Base class for effects that animate every character on its own.
///
/// Character effects stack: a falling effect followed by a wave effect applies
/// both to each character. Lines only break between words.
abstract class CharacterEffect extends TextEffect {
  const CharacterEffect({super.begin, super.end, super.curve});

  @override
  EffectLayer get layer => EffectLayer.character;

  /// Transforms [child], the character at [index] out of [count].
  ///
  /// [progress] belongs to the effect as a whole. Pass it through [stagger] to
  /// animate the characters one after another.
  @protected
  Widget buildCharacter(Widget child, int index, int count, double progress);

  /// Progress of the character at [index] when characters take turns.
  ///
  /// With an [overlap] of 0 each character waits for the previous one to
  /// finish. Values closer to 1 let neighbours animate together.
  @protected
  double stagger(double progress, int index, int count, {double overlap = 0}) {
    final span = count - (count - 1) * overlap;
    return (progress * span - index * (1 - overlap)).clamp(0.0, 1.0);
  }

  @override
  Widget build(
    BuildContext context,
    AnimationController controller,
    String text,
    TextStyle? style,
    Widget child,
  ) {
    return _AnimatedCharacters(
      text: text,
      controller: controller,
      layers: [
        if (child is _AnimatedCharacters) ...child.layers,
        (effect: this, animation: animationOf(controller)),
      ],
    );
  }
}

typedef _CharacterLayer = ({
  CharacterEffect effect,
  Animation<double> animation,
});

class _AnimatedCharacters extends StatelessWidget {
  final String text;
  final AnimationController controller;
  final List<_CharacterLayer> layers;

  const _AnimatedCharacters({
    required this.text,
    required this.controller,
    required this.layers,
  });

  @override
  Widget build(BuildContext context) {
    final words = _splitWords(text);
    final count = words.fold(0, (total, word) => total + word.length);
    final alignment = _wrapAlignmentOf(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        var index = 0;
        return Wrap(
          alignment: alignment,
          children: [
            for (final word in words)
              Wrap(
                alignment: alignment,
                children: [
                  for (final character in word)
                    _animate(character, index++, count),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _animate(Widget character, int index, int count) {
    return layers.fold(
      character,
      (child, layer) => layer.effect.buildCharacter(
        child,
        index,
        count,
        layer.animation.value,
      ),
    );
  }

  /// Groups characters into words, keeping trailing whitespace with its word.
  static List<List<Widget>> _splitWords(String text) {
    final words = <List<Widget>>[];
    var startsWord = true;

    for (final character in text.characters) {
      final isSpace = character.trim().isEmpty;
      if (startsWord && !isSpace || words.isEmpty) {
        words.add([]);
      }
      words.last.add(Text(character));
      startsWord = isSpace;
    }
    return words;
  }

  static WrapAlignment _wrapAlignmentOf(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;

    return switch (DefaultTextStyle.of(context).textAlign) {
      TextAlign.center => WrapAlignment.center,
      TextAlign.end => WrapAlignment.end,
      TextAlign.left when !isLtr => WrapAlignment.end,
      TextAlign.right when isLtr => WrapAlignment.end,
      _ => WrapAlignment.start,
    };
  }
}
