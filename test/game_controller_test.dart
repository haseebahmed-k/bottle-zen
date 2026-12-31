import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pour_shift/game/data/game_preferences.dart';
import 'package:pour_shift/game/logic/game_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('undo restores the exact board and move count', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = GameController(preferences: GamePreferences());
    await controller.initialize();
    final initialBoard = controller.tubes;

    controller.tapTube(1);
    controller.tapTube(controller.level.colorCount);
    expect(controller.moveCount, 1);
    expect(controller.tubes, isNot(initialBoard));

    controller.undo();

    expect(controller.tubes, initialBoard);
    expect(controller.moveCount, 0);
    expect(controller.canUndo, isFalse);
    controller.dispose();
  });
}
