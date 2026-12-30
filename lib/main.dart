import 'package:flutter/material.dart';

import 'game/data/game_preferences.dart';
import 'game/logic/game_controller.dart';
import 'game/ui/pour_shift_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(PourShiftApp(
    controller: GameController(preferences: GamePreferences()),
  ));
}
