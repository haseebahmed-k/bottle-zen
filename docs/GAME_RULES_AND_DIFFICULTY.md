# Game Rules and Difficulty

## Pour validation

A pour is legal only when the source is non-empty, the destination differs from the source, the destination has free capacity, and it is empty or its top layer has the source top color. The moved quantity is the minimum of the source's top contiguous layer and the destination's remaining capacity. A successful pour updates both tubes in one move and records a `MoveAction`; invalid destinations leave the board unchanged.

A tube is complete only when it contains exactly its capacity in one color. The level is won when each tube is either empty or complete. Undo restores the exact pre-move tubes and decrements the move count. One additional empty tube may be added per level and is removed by restart.

Deadlock detection reports no legal source/destination pair; the interface offers undo, the temporary extra tube, or restart. It does not declare a completed board deadlocked.

## Solvability and deterministic generation

The generator builds cross-layered, two-color swap puzzles from a level-derived seed. Each color pair is split across two full tubes in opposite order, with two empty tubes reserved as temporary buffers. The canonical four-pour sequence for each pair is checked by tests through the same move validator and ends in a solved board. An unpaired final color remains in a completed tube. The resulting level depends only on its number and is never hardcoded.

Difficulty parameters are color count, number of independent color pairs, and seeded layer sizes/orientations:

| Levels | Colors | Empty tubes | Canonical solution pours |
| --- | ---: | ---: | ---: |
| 1–3 | 3 | 2 | 4 |
| 4–10 | 4–5 | 2 | 8 |
| 11–25 | 6–7 | 2 | 12 |
| 26–50 | 8–9 | 2 | 16 |
| 51+ | 9–11 | 2 | 16–20 |

Early levels use fewer colors and one solvable color pair. Later levels add independently solvable pairs and more varied layer sizes and orientations. Each pair takes four pours; the exact color count steps up gradually within each band. Level seeds are stable across app launches. Hidden layers are reserved for a future mode; standard levels never obscure colors.

## Persistence

`shared_preferences` stores the current level, highest unlocked level, and sound/haptics preferences. A level only unlocks after completion.
