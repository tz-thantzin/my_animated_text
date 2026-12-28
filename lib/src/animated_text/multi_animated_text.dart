import 'package:flutter/widgets.dart';

import '../../animated_text_base.dart';
import '../config/duration.dart';
import '../config/text_effect.dart';

/// Plays a stack of [effects] on a single piece of text.
///
/// Every ready-made widget in this package is a [MultiAnimatedText] with a
/// preset effect list, so all of them accept the same playback options and can
/// be extended with `withEffects()` or `compose()`.
///
/// Screen readers always get the full [text]. When the platform asks for
/// reduced motion the text is shown without any effects; to opt out, wrap the
/// widget in a [MediaQuery] with `disableAnimations: false`.
class MultiAnimatedText extends AnimatedTextBase {
  final List<TextEffect> effects;

  const MultiAnimatedText(
    super.text, {
    super.key,
    super.style,
    super.textAlign,
    super.duration = duration2000,
    super.mode = AnimatedTextMode.loop,
    super.autoStart,
    super.startDelay,
    super.repeatCount,
    super.controller,
    super.onStarted,
    super.onCompleted,
    super.onRepeated,
    required this.effects,
  });

  @override
  Widget buildAnimation(BuildContext context, AnimationController controller) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Text(text, style: style, textAlign: textAlign);
    }

    Widget current = Text(text);
    for (final layer in EffectLayer.values) {
      for (final effect in effects.where((effect) => effect.layer == layer)) {
        current = effect.build(context, controller, text, style, current);
      }
    }

    return RepaintBoundary(
      child: Semantics(
        label: text,
        excludeSemantics: true,
        child: DefaultTextStyle.merge(
          style: style,
          textAlign: textAlign,
          child: current,
        ),
      ),
    );
  }
}
