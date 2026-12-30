import 'package:flutter_test/flutter_test.dart';
import 'package:pour_shift/game/logic/pour_rules.dart';
import 'package:pour_shift/game/models/liquid_layer.dart';
import 'package:pour_shift/game/models/tube.dart';

Tube tube(List<LiquidLayer> layers) => Tube(capacity: 4, layers: layers);

void main() {
  const rules = PourRules();

  test('pours a complete top run into an empty tube', () {
    final board = [
      tube(const [LiquidLayer(colorId: 0, units: 2), LiquidLayer(colorId: 1, units: 2)]),
      tube(const []),
    ];

    final result = rules.pour(board, 0, 1)!;

    expect(result.action.units, 2);
    expect(result.tubes[0].layers, const [LiquidLayer(colorId: 0, units: 2)]);
    expect(result.tubes[1].layers, const [LiquidLayer(colorId: 1, units: 2)]);
  });

  test('pours only as many matching units as fit', () {
    final board = [
      tube(const [LiquidLayer(colorId: 2, units: 3)]),
      tube(const [LiquidLayer(colorId: 2, units: 2)]),
    ];

    final result = rules.pour(board, 0, 1)!;

    expect(result.action.units, 2);
    expect(result.tubes[0].units, 1);
    expect(result.tubes[1].layers, const [LiquidLayer(colorId: 2, units: 4)]);
  });

  test('rejects empty sources, full destinations, mismatched tops, and same tube', () {
    final empty = tube(const []);
    final red = tube(const [LiquidLayer(colorId: 0, units: 4)]);
    final blue = tube(const [LiquidLayer(colorId: 1, units: 3)]);
    final partialRed = tube(const [LiquidLayer(colorId: 0, units: 2)]);

    expect(rules.pour([empty, partialRed], 0, 1), isNull);
    expect(rules.pour([partialRed, red], 0, 1), isNull);
    expect(rules.pour([blue, partialRed], 0, 1), isNull);
    expect(rules.pour([partialRed, empty], 0, 0), isNull);
    expect(rules.pour([partialRed], -1, 0), isNull);
  });

  test('detects a win only when every tube is empty or complete', () {
    final solved = [
      tube(const [LiquidLayer(colorId: 0, units: 4)]),
      tube(const []),
    ];
    final unsolved = [
      tube(const [LiquidLayer(colorId: 0, units: 2)]),
      tube(const [LiquidLayer(colorId: 1, units: 2)]),
    ];

    expect(rules.hasWon(solved), isTrue);
    expect(rules.hasWon(unsolved), isFalse);
    expect(rules.hasAnyMove(unsolved), isFalse);
  });
}
