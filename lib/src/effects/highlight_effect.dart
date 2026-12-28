import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../config/text_effect.dart';

/// Sweeps a marker stroke behind the text in reading direction.
///
/// Lower the [thickness] to turn the stroke into an underline. Longer text is
/// marked line by line.
class HighlightEffect extends TextEffect {
  final Color color;

  /// Share of the line height that is covered, measured from the bottom.
  final double thickness;

  final Radius radius;

  const HighlightEffect({
    this.color = const Color(0xFFFFEB3B),
    this.thickness = 1.0,
    this.radius = const Radius.circular(2),
    super.begin,
    super.end,
    super.curve = Curves.easeInOut,
  }) : assert(thickness > 0.0 && thickness <= 1.0);

  @override
  EffectLayer get layer => EffectLayer.widget;

  @override
  HighlightEffect copyWithTiming({double? begin, double? end, Curve? curve}) {
    return HighlightEffect(
      color: color,
      thickness: thickness,
      radius: radius,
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
    final progress = animationOf(controller);

    // Look the style up below the widget, where the text alignment is known.
    return Builder(
      builder: (context) {
        final defaults = DefaultTextStyle.of(context);
        return CustomPaint(
          painter: _HighlightPainter(
            progress: progress,
            color: color,
            thickness: thickness,
            radius: radius,
            text: TextSpan(text: text, style: defaults.style),
            textAlign: defaults.textAlign ?? TextAlign.start,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          ),
          child: child,
        );
      },
    );
  }
}

class _HighlightPainter extends CustomPainter {
  final Animation<double> progress;
  final Color color;
  final double thickness;
  final Radius radius;
  final TextSpan text;
  final TextAlign textAlign;
  final TextDirection textDirection;
  final TextScaler textScaler;

  _HighlightPainter({
    required this.progress,
    required this.color,
    required this.thickness,
    required this.radius,
    required this.text,
    required this.textAlign,
    required this.textDirection,
    required this.textScaler,
  }) : super(repaint: progress);

  // The lines only change with the size, not with every frame.
  Size? _measuredSize;
  List<Rect> _lines = const [];

  /// Finds the lines of the text, which can be narrower than the widget.
  List<Rect> _linesFor(Size size) {
    if (size == _measuredSize) return _lines;

    final painter = TextPainter(
      text: text,
      textAlign: textAlign,
      textDirection: textDirection,
      textScaler: textScaler,
      // The spare pixel keeps rounding from wrapping the last word.
    )..layout(minWidth: size.width, maxWidth: size.width + 1);
    _lines = [
      for (final line in painter.computeLineMetrics())
        Rect.fromLTWH(
          line.left,
          line.baseline - line.ascent,
          line.width,
          line.height,
        ),
    ];
    painter.dispose();
    _measuredSize = size;
    return _lines;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lines = _linesFor(size);
    final length = lines.fold(0.0, (sum, line) => sum + line.width);
    final paint = Paint()..color = color;

    var remaining = length * progress.value.clamp(0.0, 1.0);
    for (final line in lines) {
      if (remaining <= 0) break;

      final width = math.min(remaining, line.width);
      final height = line.height * thickness;
      final left = textDirection == TextDirection.ltr
          ? line.left
          : line.right - width;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, line.bottom - height, width, height),
          radius,
        ),
        paint,
      );
      remaining -= width;
    }
  }

  @override
  bool shouldRepaint(_HighlightPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        color != oldDelegate.color ||
        thickness != oldDelegate.thickness ||
        radius != oldDelegate.radius ||
        text != oldDelegate.text ||
        textAlign != oldDelegate.textAlign ||
        textDirection != oldDelegate.textDirection ||
        textScaler != oldDelegate.textScaler;
  }
}
