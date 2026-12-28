import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_animated_text/my_animated_text.dart';

const _second = Duration(seconds: 1);
const _tenth = Duration(milliseconds: 100);

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);

/// Pumps [child] in a box of the given [width] and starts its animation.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 400,
  bool reduceMotion = false,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: child,
          ),
        ),
      ),
    ),
  );
  // Animations start after the first frame.
  await tester.pump();
}

Future<void> _pumpFor(WidgetTester tester, Duration duration) async {
  for (var time = Duration.zero; time < duration; time += _tenth) {
    await tester.pump(_tenth);
  }
}

double _opacity(WidgetTester tester) =>
    tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value;

String _plainText(WidgetTester tester) =>
    tester.widget<RichText>(find.byType(RichText)).text.toPlainText();

void main() {
  group('playback', () {
    late List<String> log;

    FadeText fade({
      AnimatedTextMode mode = AnimatedTextMode.forward,
      Duration duration = _second,
      Duration startDelay = Duration.zero,
      int? repeatCount,
      AnimationController? controller,
      bool autoStart = true,
    }) {
      return FadeText(
        'Hi',
        mode: mode,
        duration: duration,
        startDelay: startDelay,
        repeatCount: repeatCount,
        controller: controller,
        autoStart: autoStart,
        onStarted: () => log.add('started'),
        onCompleted: () => log.add('completed'),
        onRepeated: () => log.add('repeated'),
      );
    }

    setUp(() => log = []);

    testWidgets('forward starts and completes', (tester) async {
      await _pump(tester, fade());
      expect(log, ['started']);

      await tester.pumpAndSettle();
      expect(log, ['started', 'completed']);
      expect(_opacity(tester), 1.0);
    });

    testWidgets('reverse starts on the last frame', (tester) async {
      await _pump(tester, fade(mode: AnimatedTextMode.reverse));
      expect(log, ['started']);
      expect(_opacity(tester), 1.0);

      await tester.pumpAndSettle();
      expect(log, ['started', 'completed']);
      expect(_opacity(tester), 0.0);
    });

    testWidgets('loop reports every repetition', (tester) async {
      await _pump(tester, fade(mode: AnimatedTextMode.loop));
      await _pumpFor(tester, const Duration(milliseconds: 2500));

      expect(log, ['started', 'repeated', 'repeated']);
    });

    testWidgets('reverseLoop reports every turn', (tester) async {
      await _pump(tester, fade(mode: AnimatedTextMode.reverseLoop));
      await _pumpFor(tester, const Duration(milliseconds: 2500));

      expect(log, ['started', 'repeated', 'repeated']);
    });

    testWidgets('repeatCount stops a loop on its last frame', (tester) async {
      await _pump(tester, fade(mode: AnimatedTextMode.loop, repeatCount: 2));
      await tester.pumpAndSettle();

      expect(log, ['started', 'repeated', 'completed']);
      expect(_opacity(tester), 1.0);
    });

    testWidgets('repeatCount of 2 plays there and back', (tester) async {
      await _pump(
        tester,
        fade(mode: AnimatedTextMode.reverseLoop, repeatCount: 2),
      );
      await tester.pumpAndSettle();

      expect(log, ['started', 'repeated', 'completed']);
      expect(_opacity(tester), 0.0);
    });

    testWidgets('a finished loop can be started again', (tester) async {
      const mode = AnimatedTextMode.loop;
      await _pump(tester, fade(mode: mode, repeatCount: 1));
      await tester.pumpAndSettle();
      await _pump(tester, fade(mode: mode, repeatCount: 1, autoStart: false));
      log.clear();

      await _pump(tester, fade(mode: mode, repeatCount: 1));
      await _pumpFor(tester, const Duration(milliseconds: 500));
      expect(log, ['started']);
      expect(_opacity(tester), closeTo(0.5, 0.01));

      await tester.pumpAndSettle();
      expect(log, ['started', 'completed']);
    });

    testWidgets('startDelay holds the first frame', (tester) async {
      await _pump(tester, fade(startDelay: _second));
      await _pumpFor(tester, const Duration(milliseconds: 900));
      expect(log, isEmpty);
      expect(_opacity(tester), 0.0);

      await _pumpFor(tester, const Duration(milliseconds: 200));
      expect(log, ['started']);
      await tester.pumpAndSettle();
    });

    testWidgets('startDelay is dropped with the widget', (tester) async {
      await _pump(tester, fade(startDelay: _second));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(_second);

      expect(log, isEmpty);
    });

    testWidgets('a new duration applies to a running loop', (tester) async {
      const mode = AnimatedTextMode.loop;
      await _pump(tester, fade(mode: mode, duration: _second * 10));
      await _pump(tester, fade(mode: mode));
      await _pumpFor(tester, const Duration(milliseconds: 500));

      expect(_opacity(tester), closeTo(0.5, 0.05));
    });

    testWidgets('callbacks may call setState', (tester) async {
      var starts = 0;
      late StateSetter update;
      var mode = AnimatedTextMode.forward;

      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return FadeText(
              'Started $starts times',
              mode: mode,
              duration: _second,
              onStarted: () => setState(() => starts++),
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      update(() => mode = AnimatedTextMode.reverse);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(starts, 2);
    });

    testWidgets('an external controller can come and go', (tester) async {
      final controller = AnimationController(vsync: tester, duration: _second);

      await _pump(tester, fade());
      await _pump(tester, fade(controller: controller));
      await _pump(tester, fade());
      controller.dispose();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(log.last, 'completed');
    });

    group('controls', () {
      final key = GlobalKey<AnimatedTextState>();
      AnimatedTextState state() => key.currentState!;

      FadeText controlled(
        AnimatedTextMode mode, {
        bool autoStart = true,
        Duration startDelay = Duration.zero,
        int? repeatCount,
      }) {
        return FadeText(
          'Hi',
          key: key,
          mode: mode,
          duration: _second,
          autoStart: autoStart,
          startDelay: startDelay,
          repeatCount: repeatCount,
          onStarted: () => log.add('started'),
          onCompleted: () => log.add('completed'),
          onRepeated: () => log.add('repeated'),
        );
      }

      testWidgets('pause holds the frame and play continues', (tester) async {
        for (final mode in AnimatedTextMode.values) {
          log.clear();
          await tester.pumpWidget(const SizedBox());
          await _pump(tester, controlled(mode));
          await _pumpFor(tester, const Duration(milliseconds: 300));

          state().pause();
          final paused = _opacity(tester);
          await _pumpFor(tester, _second);
          expect(_opacity(tester), paused, reason: '$mode');
          expect(state().isPlaying, isFalse);

          state().play();
          await tester.pump();
          await tester.pump(_tenth);
          final step = mode == AnimatedTextMode.reverse ? -0.1 : 0.1;
          expect(_opacity(tester), closeTo(paused + step, 0.01));
          expect(state().isPlaying, isTrue);
          expect(log, ['started'], reason: '$mode');
        }
      });

      testWidgets('play keeps the direction of a reverse loop', (tester) async {
        await _pump(
          tester,
          controlled(AnimatedTextMode.reverseLoop, repeatCount: 3),
        );
        await _pumpFor(tester, const Duration(milliseconds: 1400));
        state().pause();
        final paused = _opacity(tester);

        state().play();
        await tester.pump();
        await tester.pump(_tenth);
        expect(_opacity(tester), closeTo(paused - 0.1, 0.01));

        await tester.pumpAndSettle();
        expect(log, ['started', 'repeated', 'repeated', 'completed']);
        expect(_opacity(tester), 1.0);
      });

      testWidgets('play starts text that has not started or is done', (
        tester,
      ) async {
        await _pump(
          tester,
          controlled(AnimatedTextMode.forward, autoStart: false),
        );
        expect(log, isEmpty);

        state().play();
        await tester.pumpAndSettle();
        state().play();
        await tester.pumpAndSettle();
        expect(log, ['started', 'completed', 'started', 'completed']);
      });

      testWidgets('pause cancels a pending start', (tester) async {
        await _pump(
          tester,
          controlled(AnimatedTextMode.forward, startDelay: _second),
        );
        state().pause();
        await _pumpFor(tester, _second * 2);
        expect(log, isEmpty);
      });

      testWidgets('restart begins again and resets the count', (tester) async {
        await _pump(tester, controlled(AnimatedTextMode.loop, repeatCount: 2));
        await _pumpFor(tester, const Duration(milliseconds: 1500));

        state().restart();
        await tester.pump();
        expect(_opacity(tester), closeTo(0.0, 0.01));

        log.clear();
        await tester.pumpAndSettle();
        expect(log, ['repeated', 'completed']);
      });

      testWidgets('pausing often does not count as repeating', (tester) async {
        await _pump(tester, controlled(AnimatedTextMode.loop));
        for (var i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 17));
          state().pause();
          state().play();
          await tester.pump();
        }
        expect(log, ['started']);
      });
    });

    testWidgets('rebuilding leaves no listeners behind', (tester) async {
      final controller = _CountingController(vsync: tester, duration: _second);
      addTearDown(controller.dispose);

      for (var i = 0; i < 10; i++) {
        await _pump(tester, fade(controller: controller, autoStart: false));
      }
      expect(controller.statusListeners, 1);

      await tester.pumpWidget(const SizedBox());
      expect(controller.statusListeners, 0);
    });
  });

  group('MultiAnimatedText', () {
    testWidgets('every preset survives a full loop', (tester) async {
      const text = 'Hello big world 👋🏽';
      final presets = <Widget>[
        BlurText(text),
        BouncingText(text),
        CirclingText(text),
        ColorizedText(text),
        CountText(to: 100),
        const FadeText(text),
        const FallingText(text),
        FlipText(text),
        HighlightText(text),
        MarqueeText(text),
        PopText(text),
        RotationText(text),
        ScaleText(text),
        ScrambleText(text),
        const ShadowText(text),
        ShakeText(text),
        ShimmerText(text),
        SlideText(text),
        TypewriterText(text, cursor: '|'),
        WaveMotionText(text),
        WavingGradientText(text),
      ];

      for (final preset in presets) {
        await _pump(tester, preset, width: 120);
        await _pumpFor(tester, _second * 4);
        expect(tester.takeException(), isNull, reason: '$preset');
      }
    });

    testWidgets('empty text is fine', (tester) async {
      for (final effect in const <TextEffect>[
        BounceEffect(),
        CirclingEffect(),
        MarqueeEffect(),
        ScrambleEffect(),
        TypewriterEffect(cursor: '|'),
      ]) {
        await _pump(tester, MultiAnimatedText('', effects: [effect]));
        await _pumpFor(tester, _second);
        expect(tester.takeException(), isNull, reason: '$effect');
      }
    });

    testWidgets('curves may overshoot', (tester) async {
      const curve = Curves.elasticInOut;
      final base = 'Hello'.animate(duration: _second);

      for (final widget in [
        base.bounce(duration: _second, curve: curve),
        base.fall(duration: _second, curve: curve),
        base.pop(duration: _second, curve: curve),
        base.blur(duration: _second, curve: curve),
        base.flip(duration: _second, curve: curve),
        base.shadow(blurBegin: 0, duration: _second, curve: curve),
        base.scramble(duration: _second, curve: curve),
        base.typewriter(duration: _second, curve: curve),
        base.highlight(duration: _second, curve: curve),
      ]) {
        await _pump(tester, widget);
        await _pumpFor(tester, _second);
        expect(tester.takeException(), isNull, reason: '${widget.effects}');
      }
    });

    testWidgets('screen readers get the whole text once', (tester) async {
      final semantics = tester.ensureSemantics();

      for (final widget in [
        BouncingText('Hello'),
        MarqueeText('Hello'),
        TypewriterText('Hello'),
        ScrambleText('Hello'),
      ]) {
        await _pump(tester, widget);
        expect(find.bySemanticsLabel('Hello'), findsOneWidget);
      }
      semantics.dispose();
    });

    testWidgets('reduced motion shows plain text', (tester) async {
      await _pump(tester, CirclingText('Hello'), reduceMotion: true);

      expect(find.text('Hello'), findsOneWidget);
      expect(find.byType(RotationTransition), findsNothing);
    });

    testWidgets('withEffects and compose keep the options', (tester) async {
      final text = const FadeText(
        'Hi',
        textAlign: TextAlign.center,
        startDelay: _second,
        repeatCount: 3,
      ).withEffect(const ScaleEffect()).compose().shimmer();

      expect(text.effects, hasLength(3));
      expect(text.textAlign, TextAlign.center);
      expect(text.startDelay, _second);
      expect(text.repeatCount, 3);
    });

    testWidgets('layout effects keep widget effects around them', (
      tester,
    ) async {
      await _pump(
        tester,
        const MultiAnimatedText('Hi', effects: [FadeEffect(), MarqueeEffect()]),
      );

      expect(find.byType(FadeTransition), findsOneWidget);
    });
  });

  group('character effects', () {
    testWidgets('break lines between words', (tester) async {
      await _pump(
        tester,
        BouncingText('ab cdef', style: const TextStyle(fontSize: 14)),
        width: 90,
      );

      final firstLine = tester.getTopLeft(find.text('a')).dy;
      final secondLine = tester.getTopLeft(find.text('c')).dy;
      expect(secondLine, greaterThan(firstLine));
      expect(tester.getTopLeft(find.text('f')).dy, secondLine);
    });

    testWidgets('follow textAlign', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: FallingText('ab', textAlign: TextAlign.right),
        ),
      );

      expect(tester.getTopRight(find.text('b')).dx, 400);
    });

    testWidgets('stack on the same characters', (tester) async {
      await _pump(
        tester,
        const MultiAnimatedText(
          'a',
          mode: AnimatedTextMode.forward,
          effects: [FallingEffect(fallHeight: 30), _Offset(Offset(10, 0))],
        ),
      );

      expect(tester.getTopLeft(find.text('a')), const Offset(10, -30));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('a')), const Offset(10, 0));
    });
  });

  group('effects', () {
    testWidgets('colorize wins over the color of the style', (tester) async {
      await _pump(
        tester,
        ColorizedText(
          'Hi',
          colors: const [_blue],
          style: const TextStyle(color: _red),
        ),
      );

      final text = tester.widget<RichText>(find.byType(RichText)).text;
      expect(text.style!.color, _blue);
    });

    testWidgets('shimmer accepts any number of colors', (tester) async {
      await _pump(tester, ShimmerText('Hi', colors: const [_red, _blue]));
      expect(tester.takeException(), isNull);
    });

    testWidgets('typewriter shows a cursor while typing', (tester) async {
      await _pump(
        tester,
        TypewriterText(
          'abcd',
          cursor: '|',
          duration: _second,
          mode: AnimatedTextMode.forward,
        ),
      );
      expect(_plainText(tester), '|');

      await _pumpFor(tester, const Duration(milliseconds: 600));
      expect(_plainText(tester), 'ab|');

      await tester.pumpAndSettle();
      expect(_plainText(tester), 'abcd');
    });

    testWidgets('count runs to the formatted target', (tester) async {
      await _pump(
        tester,
        CountText(from: 10, to: 20, formatter: (value) => '\$${value.round()}'),
      );
      expect(_plainText(tester), r'$10');

      await tester.pumpAndSettle();
      expect(_plainText(tester), r'$20');
    });

    testWidgets('pop overlaps neighbouring characters', (tester) async {
      await _pump(
        tester,
        PopText('ab', duration: _second, mode: AnimatedTextMode.forward),
      );
      double widthOf(String character) =>
          tester.getRect(find.text(character)).width;
      expect(widthOf('a'), 0);

      await _pumpFor(tester, const Duration(milliseconds: 500));
      expect(widthOf('a'), greaterThan(0));
      expect(widthOf('b'), greaterThan(0));

      await tester.pumpAndSettle();
      expect(widthOf('a'), closeTo(widthOf('b'), 0.01));
    });

    final marker = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter != null,
    );

    testWidgets('highlight grows in reading direction', (tester) async {
      await _pump(
        tester,
        'Hi'
            .animate(
              duration: _second,
              mode: AnimatedTextMode.forward,
              style: const TextStyle(fontSize: 20),
            )
            .highlight(
              color: _red,
              thickness: 0.5,
              duration: _second,
              curve: Curves.linear,
            ),
      );
      await _pumpFor(tester, const Duration(milliseconds: 500));

      // The test font draws 20x20 glyphs, so the text is 40 wide.
      expect(
        marker,
        paints..rrect(
          rrect: RRect.fromLTRBR(0, 10, 20, 20, const Radius.circular(2)),
          color: _red,
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('highlight covers the text, not the widget', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: HighlightText(
            'Hi',
            color: _red,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 20),
            mode: AnimatedTextMode.forward,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        marker,
        paints..rrect(
          rrect: RRect.fromLTRBR(360, 0, 400, 20, const Radius.circular(2)),
        ),
      );
    });

    testWidgets('highlight marks one line after the other', (tester) async {
      await _pump(
        tester,
        'ab cd'
            .animate(
              duration: _second,
              mode: AnimatedTextMode.forward,
              style: const TextStyle(fontSize: 20),
            )
            .highlight(duration: _second, curve: Curves.linear),
        width: 60,
      );
      await _pumpFor(tester, const Duration(milliseconds: 750));

      const radius = Radius.circular(2);
      expect(
        marker,
        paints
          ..rrect(rrect: RRect.fromLTRBR(0, 0, 40, 20, radius))
          ..rrect(rrect: RRect.fromLTRBR(0, 20, 24, 40, radius)),
      );
      await tester.pumpAndSettle();
    });
  });

  group('marquee', () {
    final copies = find.text('A long message in motion');

    testWidgets('continues where the last loop stopped', (tester) async {
      await _pump(
        tester,
        MarqueeText('A long message in motion', speed: 50, duration: _second),
      );
      await _pumpFor(tester, const Duration(milliseconds: 900));
      expect(tester.getTopLeft(copies.first).dx, closeTo(-45, 0.01));

      await _pumpFor(tester, const Duration(milliseconds: 200));
      expect(tester.getTopLeft(copies.first).dx, closeTo(-55, 0.01));
    });

    testWidgets('fills the line when the text is short', (tester) async {
      await _pump(
        tester,
        MarqueeText('Hi', style: const TextStyle(fontSize: 10), spacing: 10),
        width: 300,
      );
      await _pumpFor(tester, const Duration(milliseconds: 500));

      final last = tester.getTopRight(find.text('Hi').last).dx;
      expect(last, greaterThanOrEqualTo(300 - 10));
    });

    testWidgets('grows with the text scale', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: MarqueeText('Hi', style: const TextStyle(fontSize: 10)),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(MarqueeText)).height, 20);
    });
  });

  group('fluent timeline', () {
    TextEffect lastEffect(AnimateText text) => text.effects.last;

    test('places effects one after another', () {
      final text = 'Hi'
          .animate(duration: _second)
          .fade(duration: const Duration(milliseconds: 200))
          .then(delay: const Duration(milliseconds: 100))
          .scale(duration: const Duration(milliseconds: 400));

      expect(lastEffect(text).begin, closeTo(0.3, 1e-9));
      expect(lastEffect(text).end, closeTo(0.7, 1e-9));
      expect(text.cursor, const Duration(milliseconds: 700));
    });

    test('overlaps effects without advanceCursor', () {
      final text = 'Hi'
          .animate(duration: _second)
          .fade(duration: _second, advanceCursor: false)
          .scale(duration: _second);

      expect(lastEffect(text).begin, 0.0);
    });

    test('keeps a valid window past the end', () {
      final text = 'Hi'
          .animate(duration: _second)
          .fade(duration: _second)
          .scale(duration: _second);

      expect(lastEffect(text).begin, lessThan(lastEffect(text).end));
      expect(lastEffect(text).end, 1.0);
    });
  });

  group('AnimatedTextCarousel', () {
    late GlobalKey<AnimatedTextCarouselState> key;
    AnimatedTextCarouselState state() => key.currentState!;

    setUp(() => key = GlobalKey());

    testWidgets('can be const and advances on its own', (tester) async {
      await _pump(
        tester,
        const AnimatedTextCarousel(phrases: ['one', 'two'], interval: _second),
      );
      expect(find.text('one'), findsOneWidget);

      await tester.pump(_second);
      await tester.pump(_second ~/ 2);
      expect(find.text('two'), findsOneWidget);
      expect(find.text('one'), findsNothing);
    });

    testWidgets('wraps manual navigation', (tester) async {
      final changes = <int>[];
      await _pump(
        tester,
        AnimatedTextCarousel(
          key: key,
          phrases: const ['one', 'two', 'three'],
          autoPlay: false,
          onChanged: changes.add,
        ),
      );

      state().previous();
      state().next();
      state().show(-2);
      state().show(4);
      expect(changes, [2, 0, 1]);
      expect(state().index, 1);
    });

    testWidgets('builds phrases with phraseBuilder', (tester) async {
      await _pump(
        tester,
        AnimatedTextCarousel(
          phrases: const ['one'],
          phraseBuilder: (context, phrase) => FadeText(phrase),
        ),
      );

      expect(find.widgetWithText(FadeText, 'one'), findsOneWidget);
    });

    testWidgets('rejects an empty list', (tester) async {
      await _pump(tester, const AnimatedTextCarousel(phrases: []));
      expect(tester.takeException(), isAssertionError);
    });
  });
}

/// Moves characters by a fixed distance, as a stand-in for a custom effect.
class _Offset extends CharacterEffect {
  final Offset offset;

  const _Offset(this.offset, {super.begin, super.end, super.curve});

  @override
  _Offset copyWithTiming({double? begin, double? end, Curve? curve}) {
    return _Offset(
      offset,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      curve: curve ?? this.curve,
    );
  }

  @override
  Widget buildCharacter(Widget child, int index, int count, double progress) {
    return Transform.translate(offset: offset, child: child);
  }
}

class _CountingController extends AnimationController {
  int statusListeners = 0;

  _CountingController({required super.vsync, super.duration});

  @override
  void addStatusListener(AnimationStatusListener listener) {
    statusListeners++;
    super.addStatusListener(listener);
  }

  @override
  void removeStatusListener(AnimationStatusListener listener) {
    statusListeners--;
    super.removeStatusListener(listener);
  }
}
