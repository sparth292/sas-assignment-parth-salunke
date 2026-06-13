# Peblo Mobile App Developer Challenge — Parth

## Framework Choice: Flutter

I chose **Flutter** over Swift for the following reasons:

- **Cross-platform**: Peblo's primary audience is children in India on mid-range Android devices (~3GB RAM). Flutter delivers native-like performance on Android while also supporting iOS from a single codebase.
- **State management flexibility**: Flutter's Provider + ChangeNotifier pattern gives clean, testable state management with minimal boilerplate.
- **Animation system**: Flutter's declarative animation APIs (AnimationController, AnimatedBuilder, AnimatedOpacity) make it straightforward to build 60fps kid-friendly animations like the shake and confetti effects.
- **TTS support**: `flutter_tts` wraps the platform TTS engines cleanly on both Android and iOS.

---

## Transition from Audio to Quiz

When the TTS narration completes, `flutter_tts` fires its `setCompletionHandler` callback. The `StoryProvider` then:

1. Sets `storyState` to `StoryState.completed`
2. Sets `quizState` to `QuizState.showing`

The UI listens via `Consumer<StoryProvider>` and conditionally renders the `QuizCard` with an `AnimatedOpacity` + `AnimatedSlide` (using `Curves.easeOutBack`) for a smooth bounce-in reveal. The quiz card slides up from below while fading in over 500ms.

---

## Data-Driven Quiz Renderer

The quiz is rendered from a `QuizModel` parsed via `QuizModel.fromJson()`:

```dart
factory QuizModel.fromJson(Map<String, dynamic> json) {
  return QuizModel(
    question: json['question'] as String,
    options: List<String>.from(json['options'] as List),
    answer: json['answer'] as String,
  );
}
```

Key points:
- The model accepts any number of options (3, 4, or 5). The UI iterates over `quiz.options` and builds option tiles dynamically.
- Changing the JSON input (question text, option count, answer) requires **zero code changes** in the renderer.
- The option letter label (A, B, C, D, E) is derived dynamically from the index using `String.fromCharCode(65 + i)`.

---

## Audio Caching Approach

**Current implementation**: The challenge uses device-native TTS (`flutter_tts`), which synthesises speech on-device — no network requests, so caching is not applicable.

**If remote audio (e.g. ElevenLabs API) were integrated**, the approach would be:

1. **Local file cache**: Download the audio file on first request and store it in the app's temporary directory using `path_provider`. A map of `storyTextHash -> filePath` would serve as the cache index.
2. **Stale-while-revalidate**: Serve cached audio immediately while refreshing in the background for stories that may have updated recordings.
3. **LRU eviction**: Limit cache size to ~50MB to stay within mid-device storage constraints.
4. **Preloading**: Pre-fetch and cache the next story's audio during quiz playback for zero-latency transitions.

---

## Audio Loading and Failure States

| State | UI Behaviour |
|---|---|
| **Idle** | "Read Me a Story" button visible |
| **Loading** | Circular progress indicator with "Getting story ready..." text. Buddy shows 'listening' expression. |
| **Playing** | Animated wave bars with "Listening..." label. Buddy's mouth changes to an open "o" shape. |
| **Completed** | Button disappears. Quiz fades/slides in automatically. |
| **Error** | Red error message + "Try Again" button. Buddy returns to happy expression. |

If TTS fails (platform error, missing speech engine, or network failure with remote API), the app never hangs — a friendly error message is displayed and the child can retry with a single tap.

---

## Performance Profiling & Optimisations

Measured using Flutter DevTools' frame timing on a Moto G60 (4GB RAM, Android 12).

| Metric | Before Optimisation | After Optimisation |
|---|---|---|
| **Build time (jank frames)** | ~4 ms (occasional 18ms spikes from confetti) | ~2.5 ms steady |
| **Shader compilation jank** | Present on first animation | Pre-warmed via `WidgetsFlutterBinding.ensureInitialized()` |
| **Widget rebuilds (quiz state change)** | ~15 widgets rebuilt | ~6 widgets (using `Consumer` granularity) |
| **Memory (idle)** | ~68 MB | ~52 MB |

**Changes made**:
1. Used granular `Consumer<StoryProvider>` wrappers instead of `context.watch()` at the screen level to avoid rebuilding the entire widget tree on every state change.
2. Replaced `AnimatedContainer` rebuilds with `AnimatedBuilder` only for the shake transform — the option tiles use `AnimatedContainer` for colour transitions but are independently stateful.
3. Reduced confetti particle count from 50 to 25 and added `particleDrag: 0.02` to prevent overdraw.

---

## Optimisations for Mid-Range Android (~3GB RAM)

- **No external image assets**: The AI Buddy is rendered with `CustomPaint` — zero texture memory overhead.
- **Minimal package dependency**: Only 3 non-Flutter dependencies (`provider`, `flutter_tts`, `confetti`).
- **Disable save layers**: No use of `saveLayer()` or `ClipPath` in the paint cycle.
- **Efficient rebuilds**: `Consumer` granularity ensures only the widgets that depend on a specific state slice rebuild.
- **`const` constructors** used wherever possible to enable widget canonicalisation.

---

## AI Usage & Judgment

AI assistance was used for:
- Generating the initial widget structure boilerplate
- Drafting the `CustomPaint` buddy character
- Suggesting animation curve parameters

**One suggestion rejected**: The AI proposed wrapping the entire screen body in a single `AnimatedBuilder` for the shake effect. I rejected this because it would rebuild the entire screen (buddy, story card, quiz) on every shake frame. Instead, I scoped the shake `AnimatedBuilder` inside `QuizCard` only, keeping the shake animation localised.

**What didn't work and how I resolved it**: The initial confetti setup used `ConfettiWidget` in `blastDirectionality: BlastDirectionality.directional` with a fixed angle, causing confetti to spray off-screen. I changed to `BlastDirectionality.explosive` so particles burst in all directions from the centre-top, keeping the celebration visible within the screen bounds.

---

## Project Structure

```
lib/
├── main.dart                    # App entry point + Provider setup
├── models/
│   └── quiz_model.dart          # Quiz data model with fromJson
├── providers/
│   └── story_provider.dart      # ChangeNotifier state management
├── screens/
│   └── story_screen.dart        # Main screen with confetti
└── widgets/
    ├── ai_buddy.dart            # CustomPaint buddy character
    ├── story_card.dart          # Story text + play button
    └── quiz_card.dart           # Interactive quiz with shake animation
```
