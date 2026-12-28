## 3.1.0

New:

- Added `PopText`, `HighlightText` and `CountText` with matching effects and fluent `.pop()`, `.highlight()` and `.count()`.
- Added playback controls: give any animated text a `GlobalKey<AnimatedTextState>` to `play()`, `pause()` or `restart()` it.
- Added `startDelay`, `repeatCount` and `textAlign` to every animated text widget and to `.animate()`.
- Character effects now stack, so `.fall().wave()` applies both to each letter.
- Custom effects are supported: extend the newly exported `TextEffect` or `CharacterEffect` and pass the result to `addEffect()`.
- Exported `AnimatedTextBase` for animated text widgets of your own.
- Added a blinking `cursor` to `TypewriterText`, `amplitude` to `WaveMotionText`, and `phraseBuilder` to `AnimatedTextCarousel`.
- Text is shown without effects when the platform asks for reduced motion, and screen readers always get the full text.

Changed:

- `MarqueeText` moves at exactly `speed` pixels per second and continues across loops instead of jumping back. Negative speeds scroll to the right. Its height now follows the text style and text scale.
- Character effects break lines between words instead of inside them.
- `onStarted` fires once per playback, and `onRepeated` fires for every repetition or change of direction.
- The package no longer imports the Material library.

Fixed:

- `onRepeated` never fired in `loop` mode, and `reverse` mode reported `onCompleted` when it started.
- `ColorizedText` had no effect when the style already had a color.
- `ShimmerText` threw with anything other than three colors.
- Character, blur and shadow effects threw or misbehaved with overshooting curves such as `Curves.easeOutBack`.
- `MarqueeEffect` and `CirclingEffect` dropped effects listed before them, and ignored the ambient text style and text scale.
- Changing `duration` had no effect on a running loop.
- Swapping an external controller in and out threw, and rebuilding with one leaked listeners.
- `AnimatedTextCarousel` could not be created as `const`.

## 3.0.0

- Added recorded GIF previews for every named text animation, both composition APIs, and `AnimatedTextCarousel` to the package README.
- Added `ScrambleText`, `ScrambleEffect`, and fluent `.scramble()` with Unicode-aware grapheme handling, seeded reveal order, adjustable symbol speed, and a recorded example GIF.
- Added `AnimatedTextCarousel`, a phrase rotator with animated transitions, timed playback, hover pause, and manual controls. Manual changes restart the playback interval, and phrase updates animate consistently.
- Improved package documentation and raised the package to its 3.x major release while retaining the existing effect and composition APIs.

## 2.2.0

- Added three new composable effects: `BlurEffect`, `FlipEffect`, and `ShakeEffect`.
- Added new ready-to-use widgets: `BlurText`, `FlipText`, and `ShakeText`.
- Extended the fluent API with `.blur()`, `.flip()`, and `.shake()` so the new effects work naturally in multi-effect timelines.
- Updated the example app to showcase the new effects in both chained and preset-style demos.

## 2.1.0

- Refined the example app into a cleaner showcase with grouped sections and more practical demos.
- Added more animation style examples, including ScaleText, ShadowText, BouncingText, FallingText, ColorizedText, WavingGradientText, and CirclingText.
- Expanded fluent composition demos to better show overlapping and sequential multi-effect timelines.
- Fixed the example app deprecation warning by replacing `withOpacity()` with `withValues()`.
- Fixed the example widget test to use the current example app instead of the old counter template.

## 2.0.1

- Update README.md.

## 2.0.0

- Refactored multi-effect support so multiple text effects can be applied more reliably at once.
- Improved animation composition behavior and overall performance.
- `CirclingText` now automatically adjusts radius based on text length.
- Optimized rendering for large texts and multiple effects.

## 1.0.1

- Added publisher information in `pubspec.yaml`.

## 1.0.0

- Added `BouncingText` for sequential character bounce animation.
- Added `ShadowText` for animated text shadow effects.

## 0.0.2

- Removed unnecessary animation start code.

## 0.0.1

- Initial release.
- Added `SlideText`, `TypewriterText`, `WaveMotionText`, `WavingGradientText`, `ShimmerText`, `FadeText`, `ScaleText`, `RotationText`, `MarqueeText`, `FallingText`, and `ColorizedText`.
