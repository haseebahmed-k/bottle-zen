# Architecture

## Structure

- `lib/main.dart` boots the application.
- `lib/game/models/` contains immutable, UI-independent puzzle data.
- `lib/game/logic/` contains move validation, game state transitions, and deterministic level generation.
- `lib/game/data/` persists progression and preferences with `shared_preferences`.
- `lib/game/ui/` contains screens, reusable controls, and custom-painted tubes.
- `test/` contains domain and generator tests.

## State and animation

`GameController` is a `ChangeNotifier` application controller. It owns the active immutable `GameLevel`, selected tube, move history, move count, and transient extra-tube allowance. Widgets observe it with `AnimatedBuilder`; the domain models, rules, and level generator import no Flutter UI types.

Flutter animations are presentation-only. `AnimationController` drives tube lift, invalid-move feedback, pour stream, and completion effects. A committed domain move updates the board atomically; the painter animates the visual transition without changing game rules.

## Core models

- `LiquidLayer`: a color identifier and unit count for a contiguous run of one color.
- `Tube`: a capacity and ordered layers, bottom to top. Unit count is derived from its layers.
- `GameLevel`: level number, capacity, initial tubes, and generator seed.
- `MoveAction`: source/destination indices and the exact transferred color and unit count, sufficient for stack-based undo.

Models are immutable and can be copied to produce updated board states.
