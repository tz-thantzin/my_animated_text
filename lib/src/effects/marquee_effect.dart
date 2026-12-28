import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Scrolls the text horizontally in an endless line.
class MarqueeEffect extends TextEffect {
  /// Pixels per second. Negative values scroll to the right.
  final double speed;

  /// Gap between two repetitions of the text.
  final double spacing;

  const MarqueeEffect({
    this.speed = 50.0,
    this.spacing = 50.0,
    super.begin,
    super.end,
    super.curve = Curves.linear,
  }) : assert(spacing >= 0.0);

  @override
  EffectLayer get layer => EffectLayer.layout;

  @override
  MarqueeEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return MarqueeEffect(
      speed: speed,
      spacing: spacing,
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
    if (text.isEmpty) return const SizedBox.shrink();

    return _Marquee(
      controller: controller,
      progress: animationOf(controller),
      distance: speed * windowSecondsOf(controller),
      textSize: measureText(context, text, style),
      spacing: spacing,
      child: DefaultTextStyle.merge(maxLines: 1, child: child),
    );
  }
}

class _Marquee extends StatefulWidget {
  final AnimationController controller;
  final Animation<double> progress;

  /// Pixels covered while [progress] runs from 0 to 1.
  final double distance;
  final Size textSize;
  final double spacing;
  final Widget child;

  const _Marquee({
    required this.controller,
    required this.progress,
    required this.distance,
    required this.textSize,
    required this.spacing,
    required this.child,
  });

  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee> {
  // One run of the controller rarely ends on a full repetition of the text.
  // Counting the finished runs lets the next one continue where it stopped.
  int _finishedRuns = 0;
  double _lastValue = 0;

  @override
  void initState() {
    super.initState();
    _lastValue = widget.controller.value;
    widget.controller.addListener(_handleTick);
  }

  @override
  void didUpdateWidget(_Marquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTick);
      _finishedRuns = 0;
      _lastValue = widget.controller.value;
      widget.controller.addListener(_handleTick);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTick);
    super.dispose();
  }

  void _handleTick() {
    final value = widget.controller.value;
    final wrapped = _lastValue - value > precisionErrorTolerance;
    switch (widget.controller.status) {
      case AnimationStatus.forward when wrapped:
        _finishedRuns++;
      case AnimationStatus.dismissed:
        _finishedRuns = 0;
      default:
        break;
    }
    _lastValue = value;
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.textSize.height;
    final stride = widget.textSize.width + widget.spacing;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : widget.textSize.width;
        // One extra copy fills the space the first one leaves behind.
        final copies = (width / stride).ceil() + 1;

        return ClipRect(
          child: SizedBox(
            width: width,
            height: height,
            child: AnimatedBuilder(
              animation: widget.progress,
              builder: (context, line) {
                final travelled =
                    (_finishedRuns + widget.progress.value) * widget.distance;
                return Transform.translate(
                  offset: Offset(-(travelled % stride), 0),
                  child: line,
                );
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var copy = 0; copy < copies; copy++)
                    Positioned(left: copy * stride, child: widget.child),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
