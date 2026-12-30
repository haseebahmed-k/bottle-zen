import 'package:flutter_test/flutter_test.dart';
import 'package:pour_shift/game/logic/level_generator.dart';
import 'package:pour_shift/game/logic/pour_rules.dart';

void main() {
  const generator = LevelGenerator();
  const rules = PourRules();

  test('levels 1 through 60 are deterministic and have legal solutions', () {
    for (var number = 1; number <= 60; number++) {
      final level = generator.generate(number);
      final repeated = generator.generate(number);
      expect(repeated.seed, level.seed, reason: 'seed for level $number');
      expect(repeated.tubes, level.tubes, reason: 'board for level $number');
      expect(level.tubes.where((tube) => tube.isEmpty), hasLength(2));
      expect(rules.hasWon(level.tubes), isFalse);

      var board = level.tubes;
      for (final move in generator.canonicalSolution(level)) {
        final result = rules.pour(board, move.sourceIndex, move.destinationIndex);
        expect(result, isNotNull, reason: 'legal solution step at level $number');
        if (result == null) {
          fail('Canonical solution is invalid at level $number');
        }
        expect(result.action.colorId, move.colorId);
        expect(result.action.units, move.units);
        board = result.tubes;
      }
      expect(rules.hasWon(board), isTrue, reason: 'solved level $number');
    }
  });

  test('difficulty bands use the requested color ranges', () {
    expect(generator.colorCountFor(1), 3);
    expect(generator.colorCountFor(10), inInclusiveRange(4, 5));
    expect(generator.colorCountFor(25), inInclusiveRange(6, 7));
    expect(generator.colorCountFor(50), inInclusiveRange(8, 9));
    expect(generator.colorCountFor(60), inInclusiveRange(9, 11));
  });
}
