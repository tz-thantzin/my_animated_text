import 'dart:async';

import 'package:flutter/widgets.dart';

/// Builds the widget for one phrase of an [AnimatedTextCarousel].
typedef PhraseBuilder = Widget Function(BuildContext context, String phrase);

/// Cycles through phrases with an animated transition between each phrase.
///
/// The carousel is useful for rotating short headlines, status messages, or
/// product highlights. Set [autoPlay] to false to advance it with
/// [AnimatedTextCarouselState.next].
class AnimatedTextCarousel extends StatefulWidget {
  /// The phrases shown by the carousel.
  final List<String> phrases;

  /// Time each phrase remains visible before advancing.
  final Duration interval;

  /// Duration of the transition between phrases.
  final Duration transitionDuration;

  /// Direction in which the incoming phrase travels.
  final Axis direction;

  /// Whether phrases advance automatically.
  final bool autoPlay;

  /// Whether automatic playback pauses while the pointer is over the widget.
  final bool pauseOnHover;

  /// Builds each phrase, for example with an animation of its own.
  ///
  /// Defaults to a plain [Text]. With a builder in place, [style], [textAlign],
  /// [maxLines] and [overflow] act as defaults for the text it creates.
  final PhraseBuilder? phraseBuilder;

  /// Style applied to every phrase.
  final TextStyle? style;

  /// Alignment for each phrase.
  final TextAlign? textAlign;

  /// Maximum number of visible lines.
  final int? maxLines;

  /// Overflow behavior for long phrases.
  final TextOverflow? overflow;

  /// Called when playback or a manual control selects a different index.
  final ValueChanged<int>? onChanged;

  const AnimatedTextCarousel({
    required this.phrases,
    this.interval = const Duration(seconds: 3),
    this.transitionDuration = const Duration(milliseconds: 450),
    this.direction = Axis.vertical,
    this.autoPlay = true,
    this.pauseOnHover = false,
    this.phraseBuilder,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.onChanged,
    super.key,
  });

  @override
  State<AnimatedTextCarousel> createState() => AnimatedTextCarouselState();
}

/// State and manual controls for an [AnimatedTextCarousel].
class AnimatedTextCarouselState extends State<AnimatedTextCarousel> {
  Timer? _timer;
  int _index = 0;
  bool _hovered = false;

  /// Index of the phrase currently being displayed.
  int get index => _index;

  /// Advances to the next phrase, wrapping to the first phrase at the end.
  void next() => show(_index + 1);

  /// Moves to the previous phrase, wrapping to the final phrase at the start.
  void previous() => show(_index - 1);

  /// Shows [index], wrapping it into the available phrase range.
  void show(int index) => _show(index, manual: true);

  void _show(int index, {bool manual = false}) {
    final wrapped = index % widget.phrases.length;
    if (wrapped == _index) return;

    setState(() => _index = wrapped);
    if (manual) _syncTimer();
    widget.onChanged?.call(wrapped);
  }

  void _syncTimer() {
    _timer?.cancel();
    final isPaused = widget.pauseOnHover && _hovered;
    if (widget.autoPlay && !isPaused && widget.phrases.length > 1) {
      _timer = Timer.periodic(widget.interval, (_) => _show(_index + 1));
    }
  }

  void _setHovered(bool hovered) {
    _hovered = hovered;
    if (widget.pauseOnHover) _syncTimer();
  }

  // Lives here rather than in the constructor, where checks on a list or a
  // duration would rule out const carousels.
  bool _debugCheckConfiguration() {
    assert(widget.phrases.isNotEmpty, 'phrases must not be empty');
    assert(widget.interval > Duration.zero, 'interval must be positive');
    assert(
      widget.transitionDuration >= Duration.zero,
      'transitionDuration must not be negative',
    );
    return true;
  }

  @override
  void initState() {
    super.initState();
    assert(_debugCheckConfiguration());
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant AnimatedTextCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    assert(_debugCheckConfiguration());
    if (_index >= widget.phrases.length) {
      _index = widget.phrases.length - 1;
    }
    if (widget.autoPlay != oldWidget.autoPlay ||
        widget.interval != oldWidget.interval ||
        widget.pauseOnHover != oldWidget.pauseOnHover ||
        widget.phrases.length != oldWidget.phrases.length) {
      _syncTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phrase = widget.phrases[_index];
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Semantics(
        liveRegion: true,
        label: phrase,
        excludeSemantics: true,
        child: DefaultTextStyle.merge(
          style: widget.style,
          textAlign: widget.textAlign,
          maxLines: widget.maxLines,
          overflow: widget.overflow,
          child: AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : widget.transitionDuration,
            transitionBuilder: _buildTransition,
            child: KeyedSubtree(
              key: ValueKey((_index, phrase)),
              child:
                  widget.phraseBuilder?.call(context, phrase) ?? Text(phrase),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransition(Widget child, Animation<double> animation) {
    final begin = widget.direction == Axis.vertical
        ? const Offset(0, 0.25)
        : const Offset(0.25, 0);

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: animation.drive(
          Tween(
            begin: begin,
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: child,
      ),
    );
  }
}
