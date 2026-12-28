import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../animated_text_base.dart';
import '../config/duration.dart';
import '../config/text_effect.dart';
import '../effects/effects.dart';
import 'colorized_text.dart';
import 'multi_animated_text.dart';

/// Composes effects on a timeline, usually through `'text'.animate()`.
///
/// Each effect starts at the [cursor] and moves it to its own end, so chained
/// effects play one after another. Pass `advanceCursor: false` to let the next
/// effect overlap, or call [then] to insert a pause. Effects that run past
/// [duration] are cut off.
class AnimateText extends MultiAnimatedText {
  /// Position on the timeline where the next effect starts.
  final Duration cursor;

  /// Length of effects that do not specify a duration.
  final Duration defaultEffectDuration;

  const AnimateText(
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
    super.effects = const <TextEffect>[],
    this.cursor = Duration.zero,
    this.defaultEffectDuration = const Duration(milliseconds: 600),
  });

  AnimateText copyWith({
    Key? key,
    String? text,
    TextStyle? style,
    TextAlign? textAlign,
    Duration? duration,
    AnimatedTextMode? mode,
    bool? autoStart,
    Duration? startDelay,
    int? repeatCount,
    AnimationController? controller,
    VoidCallback? onStarted,
    VoidCallback? onCompleted,
    VoidCallback? onRepeated,
    List<TextEffect>? effects,
    Duration? cursor,
    Duration? defaultEffectDuration,
  }) {
    return AnimateText(
      text ?? this.text,
      key: key ?? this.key,
      style: style ?? this.style,
      textAlign: textAlign ?? this.textAlign,
      duration: duration ?? this.duration,
      mode: mode ?? this.mode,
      autoStart: autoStart ?? this.autoStart,
      startDelay: startDelay ?? this.startDelay,
      repeatCount: repeatCount ?? this.repeatCount,
      controller: controller ?? this.controller,
      onStarted: onStarted ?? this.onStarted,
      onCompleted: onCompleted ?? this.onCompleted,
      onRepeated: onRepeated ?? this.onRepeated,
      effects: effects ?? this.effects,
      cursor: cursor ?? this.cursor,
      defaultEffectDuration:
          defaultEffectDuration ?? this.defaultEffectDuration,
    );
  }

  /// Moves the [cursor] forward by [delay] before the next effect.
  AnimateText then({Duration delay = Duration.zero}) {
    return copyWith(cursor: _clampDuration(cursor + delay));
  }

  /// Adds [effect] at the [cursor], including effects of your own.
  AnimateText addEffect(
    TextEffect effect, {
    Duration delay = Duration.zero,
    Duration? effectDuration,
    Curve? curve,
    bool advanceCursor = true,
  }) {
    final startTime = _clampDuration(cursor + delay);
    final endTime = _clampDuration(
      startTime + (effectDuration ?? defaultEffectDuration),
    );

    // An effect past the end of the timeline still needs a non-empty window.
    const shortestWindow = 0.0001;
    final begin = math.min(_fractionOf(startTime), 1.0 - shortestWindow);
    final end = math.max(_fractionOf(endTime), begin + shortestWindow);

    return copyWith(
      effects: [
        ...effects,
        effect.copyWithTiming(begin: begin, end: end, curve: curve),
      ],
      cursor: advanceCursor ? endTime : cursor,
    );
  }

  double _fractionOf(Duration value) {
    if (duration <= Duration.zero) return 1.0;
    return (value.inMicroseconds / duration.inMicroseconds).clamp(0.0, 1.0);
  }

  Duration _clampDuration(Duration value) {
    if (value <= Duration.zero) return Duration.zero;
    return value > duration ? duration : value;
  }
}

extension AnimateTextStringExtension on String {
  /// Starts a fluent animation for this text.
  AnimateText animate({
    Key? key,
    TextStyle? style,
    TextAlign? textAlign,
    Duration duration = duration2000,
    AnimatedTextMode mode = AnimatedTextMode.loop,
    bool autoStart = true,
    Duration startDelay = Duration.zero,
    int? repeatCount,
    AnimationController? controller,
    VoidCallback? onStarted,
    VoidCallback? onCompleted,
    VoidCallback? onRepeated,
    Duration defaultEffectDuration = const Duration(milliseconds: 600),
  }) {
    return AnimateText(
      this,
      key: key,
      style: style,
      textAlign: textAlign,
      duration: duration,
      mode: mode,
      autoStart: autoStart,
      startDelay: startDelay,
      repeatCount: repeatCount,
      controller: controller,
      onStarted: onStarted,
      onCompleted: onCompleted,
      onRepeated: onRepeated,
      defaultEffectDuration: defaultEffectDuration,
    );
  }
}

extension AnimateTextEffectsExtension on AnimateText {
  /// Reveals the text through changing symbols.
  AnimateText scramble({
    String symbols = ScrambleEffect.defaultSymbols,
    ScrambleReveal reveal = ScrambleReveal.leftToRight,
    int seed = 0,
    double cyclesPerSecond = 24,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      ScrambleEffect(
        symbols: symbols,
        reveal: reveal,
        seed: seed,
        cyclesPerSecond: cyclesPerSecond,
      ),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText fade({
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeInOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      const FadeEffect(),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText scale({
    double beginScale = 0.2,
    double endScale = 1.1,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeInOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      ScaleEffect(beginScale: beginScale, endScale: endScale),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText blur({
    double beginSigma = 14.0,
    double endSigma = 0.0,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeOutCubic,
    bool advanceCursor = true,
  }) {
    return addEffect(
      BlurEffect(beginSigma: beginSigma, endSigma: endSigma),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText flip({
    FlipAxis axis = FlipAxis.vertical,
    double beginAngle = math.pi / 2,
    double endAngle = 0.0,
    Alignment alignment = Alignment.center,
    double perspective = 0.0018,
    bool fade = true,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeOutBack,
    bool advanceCursor = true,
  }) {
    return addEffect(
      FlipEffect(
        axis: axis,
        beginAngle: beginAngle,
        endAngle: endAngle,
        alignment: alignment,
        perspective: perspective,
        fade: fade,
      ),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText shake({
    ShakeAxis axis = ShakeAxis.horizontal,
    double distance = 12.0,
    int shakes = 4,
    double damping = 0.85,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      ShakeEffect(
        axis: axis,
        distance: distance,
        shakes: shakes,
        damping: damping,
      ),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText slide({
    SlideDirection direction = SlideDirection.leftToRight,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      SlideEffect(direction: direction),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText shimmer({
    List<Color> colors = defaultShimmerColors,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      ShimmerEffect(colors: colors),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText waveGradient({
    List<Color> colors = defaultWavingColors,
    WavingDirection direction = WavingDirection.leftToRight,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      WaveGradientEffect(colors: colors, direction: direction),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText colorize({
    List<Color> colors = defaultColorizeColors,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      ColorizeEffect(colors: colors),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText rotate({
    RotationDirection direction = RotationDirection.swing,
    double? degrees,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeInOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      RotationEffect(rotationDirection: direction, rotationDegrees: degrees),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText shadow({
    double blurBegin = 2.0,
    double blurEnd = 18.0,
    double offsetBegin = 0.0,
    double offsetEnd = 8.0,
    Color? color,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeInOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      ShadowEffect(
        blurBegin: blurBegin,
        blurEnd: blurEnd,
        offsetBegin: offsetBegin,
        offsetEnd: offsetEnd,
        color: color,
      ),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText bounce({
    double jumpHeight = 12.0,
    TextAnimationDirection direction = TextAnimationDirection.leftToRight,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeInOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      BounceEffect(jumpHeight: jumpHeight, direction: direction),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText fall({
    double fallHeight = 35.0,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.bounceOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      FallingEffect(fallHeight: fallHeight),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText typewriter({
    String? cursor,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      TypewriterEffect(cursor: cursor),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText wave({
    double amplitude = 5.0,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      WaveMotionEffect(amplitude: amplitude),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText circle({
    CirclingDirection direction = CirclingDirection.anticlockwise,
    double minLetterPadding = 2.0,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      CirclingEffect(direction: direction, minLetterPadding: minLetterPadding),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  AnimateText marquee({
    double speed = 50.0,
    double spacing = 50.0,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      MarqueeEffect(speed: speed, spacing: spacing),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  /// Pops the characters in one after another.
  AnimateText pop({
    double beginScale = 0.0,
    double overlap = 0.7,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.linear,
    bool advanceCursor = true,
  }) {
    return addEffect(
      PopEffect(beginScale: beginScale, overlap: overlap),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  /// Sweeps a marker stroke behind the text.
  ///
  /// Add it after color effects like [shimmer], which tint everything they wrap.
  AnimateText highlight({
    Color color = const Color(0xFFFFEB3B),
    double thickness = 1.0,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeInOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      HighlightEffect(color: color, thickness: thickness),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }

  /// Replaces the text with a number running from [from] to [to].
  AnimateText count({
    num from = 0,
    required num to,
    CountFormatter formatter = CountEffect.formatWholeNumber,
    Duration delay = Duration.zero,
    Duration? duration,
    Curve curve = Curves.easeOut,
    bool advanceCursor = true,
  }) {
    return addEffect(
      CountEffect(from: from, to: to, formatter: formatter),
      delay: delay,
      effectDuration: duration,
      curve: curve,
      advanceCursor: advanceCursor,
    );
  }
}
