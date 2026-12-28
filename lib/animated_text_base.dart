import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Defines how the animated text should play.
enum AnimatedTextMode { forward, reverse, loop, reverseLoop }

/// Base class for creating custom animated text widgets.
///
/// Handles the [AnimationController] lifecycle and common callbacks for
/// starting, completing, and repeating animations.
///
/// Subclasses must implement [buildAnimation] to define the widget's animation.
///
/// Use a [GlobalKey] of type [AnimatedTextState] to pause or replay the text.
abstract class AnimatedTextBase extends StatefulWidget {
  /// The text to animate.
  final String text;

  /// Duration of the animation. If a controller is provided, this is ignored.
  final Duration duration;

  /// Optional text style.
  final TextStyle? style;

  /// How lines are aligned. Falls back to the ambient [DefaultTextStyle].
  final TextAlign? textAlign;

  /// Determines how the animation should play.
  final AnimatedTextMode mode;

  /// Automatically start animation when the widget is initialized.
  final bool autoStart;

  /// How long to hold the first frame before [autoStart] kicks in.
  ///
  /// Give neighbouring widgets increasing delays to stagger them.
  final Duration startDelay;

  /// How many times a looping mode plays before it stops. Null loops forever.
  ///
  /// In [AnimatedTextMode.reverseLoop] each direction counts as one play, so 2
  /// plays there and back again.
  final int? repeatCount;

  /// Optional external AnimationController. If null, one will be created internally.
  final AnimationController? controller;

  /// Callback triggered when playback starts.
  final VoidCallback? onStarted;

  /// Callback triggered when playback reaches its end.
  ///
  /// Looping modes only end when [repeatCount] is set.
  final VoidCallback? onCompleted;

  /// Callback triggered each time a looping mode starts another play.
  final VoidCallback? onRepeated;

  const AnimatedTextBase(
    this.text, {
    super.key,
    this.duration = const Duration(milliseconds: 2000),
    this.style,
    this.textAlign,
    this.mode = AnimatedTextMode.forward,
    this.autoStart = true,
    this.startDelay = Duration.zero,
    this.repeatCount,
    this.controller,
    this.onStarted,
    this.onCompleted,
    this.onRepeated,
  }) : assert(repeatCount == null || repeatCount > 0);

  /// Subclasses must implement this to build the animated widget.
  Widget buildAnimation(BuildContext context, AnimationController controller);

  @override
  State<AnimatedTextBase> createState() => AnimatedTextState();
}

/// Playback controls for an animated text widget.
///
/// ```dart
/// final headline = GlobalKey<AnimatedTextState>();
///
/// SlideText('Hello', key: headline);
///
/// headline.currentState?.pause();
/// ```
// Not SingleTickerProviderStateMixin: swapping an external controller in and
// out again creates a second internal one.
class AnimatedTextState extends State<AnimatedTextBase>
    with TickerProviderStateMixin {
  AnimationController? _internalController;
  late AnimationController _controller;
  Timer? _startTimer;

  // What the previous tick looked like, used to notice when a loop wraps.
  double _lastValue = 0;
  AnimationStatus _lastStatus = AnimationStatus.dismissed;
  int _playCount = 0;

  /// Whether the animation is moving right now.
  bool get isPlaying => _controller.isAnimating;

  /// Continues a paused animation, or starts it if it is not under way.
  ///
  /// Starts right away, without waiting for [AnimatedTextBase.startDelay].
  void play() {
    if (isPlaying) return;
    _startTimer?.cancel();
    // A stopped controller keeps the status it had, so anything other than
    // completed or dismissed means it was paused halfway.
    _controller.status.isAnimating ? _play() : _start();
  }

  /// Freezes the animation on its current frame.
  void pause() {
    _startTimer?.cancel();
    _controller.stop();
  }

  /// Plays the animation from the beginning.
  void restart() {
    pause();
    _start();
  }

  @override
  void initState() {
    super.initState();
    _attachController();
    if (widget.autoStart) _scheduleStart();
  }

  void _attachController() {
    _controller =
        widget.controller ??
        (_internalController = AnimationController(
          vsync: this,
          duration: widget.duration,
          value: widget.mode == AnimatedTextMode.reverse ? 1.0 : 0.0,
        ));
    _lastValue = _controller.value;
    _lastStatus = _controller.status;
    _controller
      ..addListener(_handleTick)
      ..addStatusListener(_handleStatus);
  }

  void _detachController() {
    _controller
      ..removeListener(_handleTick)
      ..removeStatusListener(_handleStatus);
    _internalController?.dispose();
    _internalController = null;
  }

  /// Starts after the current frame so callbacks are free to call setState.
  void _scheduleStart() {
    _startTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.autoStart) return;
      if (widget.startDelay > Duration.zero) {
        _startTimer = Timer(widget.startDelay, _start);
      } else {
        _start();
      }
    });
  }

  void _start() {
    _playCount = 0;
    final isLoop =
        widget.mode == AnimatedTextMode.loop ||
        widget.mode == AnimatedTextMode.reverseLoop;
    // Unlike forward() and reverse(), repeat() has no "from" and would pick up
    // at the last frame of an earlier run.
    if (isLoop && !_controller.isAnimating) _controller.value = 0.0;
    _play(from: widget.mode == AnimatedTextMode.reverse ? 1.0 : 0.0);
  }

  /// Runs the controller in the current mode, by default from where it is now.
  void _play({double? from}) {
    switch (widget.mode) {
      case AnimatedTextMode.forward:
        _controller.forward(from: from);
      case AnimatedTextMode.reverse:
        _controller.reverse(from: from);
      case AnimatedTextMode.loop:
        _controller.repeat();
      case AnimatedTextMode.reverseLoop:
        if (_controller.status == AnimationStatus.reverse) {
          _finishReversePlay();
        } else {
          _controller.repeat(reverse: true);
        }
    }
  }

  /// Plays the rest of a backward pass, then goes on looping.
  ///
  /// repeat() always sets off forward, whichever way the text was heading.
  void _finishReversePlay() {
    _controller.reverse().whenComplete(() {
      if (!mounted) return;
      _lastStatus = AnimationStatus.reverse;
      _controller.repeat(reverse: true);
    });
  }

  void _handleTick() {
    final value = _controller.value;
    final status = _controller.status;

    // AnimationController.repeat() reports neither of these as a status of its
    // own: a loop stays "forward" and a reverse loop never completes.
    final playEnded = switch (widget.mode) {
      AnimatedTextMode.loop =>
        status == AnimationStatus.forward &&
            _lastValue - value > precisionErrorTolerance,
      AnimatedTextMode.reverseLoop =>
        status.isAnimating && _lastStatus.isAnimating && status != _lastStatus,
      AnimatedTextMode.forward || AnimatedTextMode.reverse => false,
    };

    _lastValue = value;
    _lastStatus = status;
    if (playEnded) _handlePlayEnd();
  }

  void _handlePlayEnd() {
    _playCount++;
    final limit = widget.repeatCount;
    if (limit == null || _playCount < limit) {
      widget.onRepeated?.call();
      return;
    }

    // This tick already belongs to the next play. Setting the value stops the
    // controller and settles on the frame the last play should end on.
    final endsOnFirstFrame =
        widget.mode == AnimatedTextMode.reverseLoop &&
        _controller.status == AnimationStatus.forward;
    if (endsOnFirstFrame) {
      _controller.value = 0.0;
      widget.onCompleted?.call();
    } else {
      _controller.value = 1.0; // Reported through _handleStatus.
    }
  }

  void _handleStatus(AnimationStatus status) {
    final mode = widget.mode;

    switch (status) {
      case AnimationStatus.forward:
        final isTurning =
            mode == AnimatedTextMode.reverseLoop &&
            _lastStatus == AnimationStatus.reverse;
        if (mode != AnimatedTextMode.reverse && !isTurning) {
          widget.onStarted?.call();
        }
      case AnimationStatus.reverse:
        if (mode == AnimatedTextMode.reverse) widget.onStarted?.call();
      case AnimationStatus.completed:
        if (mode != AnimatedTextMode.reverse) widget.onCompleted?.call();
      case AnimationStatus.dismissed:
        if (mode == AnimatedTextMode.reverse) widget.onCompleted?.call();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedTextBase oldWidget) {
    super.didUpdateWidget(oldWidget);

    final controllerChanged = oldWidget.controller != widget.controller;
    if (controllerChanged) {
      _detachController();
      _attachController();
    } else if (widget.controller == null &&
        oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
      // A running simulation keeps the duration it was started with.
      if (_controller.isAnimating) _play();
    }

    if (!widget.autoStart) {
      _startTimer?.cancel();
    } else if (controllerChanged ||
        !oldWidget.autoStart ||
        oldWidget.mode != widget.mode) {
      _scheduleStart();
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _detachController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.buildAnimation(context, _controller);
  }
}
