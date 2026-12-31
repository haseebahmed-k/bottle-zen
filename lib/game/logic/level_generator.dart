import 'dart:math';

import '../models/game_level.dart';
import '../models/liquid_layer.dart';
import '../models/move_action.dart';
import '../models/tube.dart';

class LevelGenerator {
  const LevelGenerator({this.capacity = 4});

  final int capacity;

  int colorCountFor(int level) {
    if (level <= 3) return 3;
    if (level <= 10) return 4 + ((level - 4) ~/ 4);
    if (level <= 25) return 6 + ((level - 11) ~/ 8);
    if (level <= 50) return 8 + ((level - 26) ~/ 13);
    final expertColors = 9 + ((level - 51) ~/ 15);
    return expertColors > 11 ? 11 : expertColors;
  }

  GameLevel generate(int level) {
    if (level < 1) throw ArgumentError.value(level, 'level', 'Must be positive.');
    final seed = (level * 104729 + 0x51A7) & 0x7fffffff;
    final random = Random(seed);
    final colors = colorCountFor(level);
    final tubes = <Tube>[];

    for (var color = 0; color + 1 < colors; color += 2) {
      final firstAmount = 1 + random.nextInt(capacity - 1);
      final firstColor = random.nextBool() ? color : color + 1;
      final secondColor = firstColor == color ? color + 1 : color;
      tubes.add(Tube(capacity: capacity, layers: [
        LiquidLayer(colorId: firstColor, units: firstAmount),
        LiquidLayer(colorId: secondColor, units: capacity - firstAmount),
      ]));
      tubes.add(Tube(capacity: capacity, layers: [
        LiquidLayer(colorId: secondColor, units: firstAmount),
        LiquidLayer(colorId: firstColor, units: capacity - firstAmount),
      ]));
    }

    if (colors.isOdd) {
      tubes.add(Tube(capacity: capacity, layers: [
        LiquidLayer(colorId: colors - 1, units: capacity),
      ]));
    }
    tubes.addAll([
      Tube(capacity: capacity, layers: const []),
      Tube(capacity: capacity, layers: const []),
    ]);

    return GameLevel(
      number: level,
      seed: seed,
      tubes: tubes,
      colorCount: colors,
      capacity: capacity,
    );
  }

  List<MoveAction> canonicalSolution(GameLevel level) {
    final moves = <MoveAction>[];
    final emptyA = level.colorCount;
    final emptyB = emptyA + 1;
    for (var pair = 0; pair < level.colorCount ~/ 2; pair++) {
      final first = pair * 2;
      final second = first + 1;
      final amount = level.tubes[first].layers.last.units;
      moves.addAll([
        MoveAction(
          sourceIndex: second,
          destinationIndex: emptyA,
          colorId: level.tubes[second].topColor!,
          units: amount,
        ),
        MoveAction(
          sourceIndex: first,
          destinationIndex: emptyB,
          colorId: level.tubes[first].topColor!,
          units: amount,
        ),
        MoveAction(
          sourceIndex: emptyA,
          destinationIndex: first,
          colorId: level.tubes[emptyA].isEmpty
              ? level.tubes[second].topColor!
              : level.tubes[emptyA].topColor!,
          units: amount,
        ),
        MoveAction(
          sourceIndex: emptyB,
          destinationIndex: second,
          colorId: level.tubes[emptyB].isEmpty
              ? level.tubes[first].topColor!
              : level.tubes[emptyB].topColor!,
          units: amount,
        ),
      ]);
    }
    return List.unmodifiable(moves);
  }
}
