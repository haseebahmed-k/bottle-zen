import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/game_preferences.dart';
import '../models/game_level.dart';
import '../models/move_action.dart';
import '../models/tube.dart';
import 'level_generator.dart';
import 'pour_rules.dart';

class GameController extends ChangeNotifier {
  GameController({
    required this.preferences,
    LevelGenerator generator = const LevelGenerator(),
    PourRules rules = const PourRules(),
  })  : _generator = generator,
        _rules = rules {
    _level = _generator.generate(1);
    _tubes = _level.tubes;
  }

  final GamePreferences preferences;
  final LevelGenerator _generator;
  final PourRules _rules;
  late GameLevel _level;
  late List<Tube> _tubes;
  final List<MoveAction> moveHistory = [];
  final List<List<Tube>> _boardHistory = [];
  int? selectedTube;
  int unlockedLevel = 1;
  int invalidMoveToken = 0;
  int? invalidTube;
  bool soundEnabled = true;
  bool hapticsEnabled = true;
  bool patternsEnabled = false;
  bool _extraTubeUsed = false;
  bool _initialized = false;
  bool get isLoading => !_initialized;

  GameLevel get level => _level;
  List<Tube> get tubes => _tubes;
  int get moveCount => moveHistory.length;
  bool get canUndo => moveHistory.isNotEmpty;
  bool get canAddExtraTube => !_extraTubeUsed;
  bool get hasWon => _rules.hasWon(_tubes);
  bool get isDeadlocked => !hasWon && !_rules.hasAnyMove(_tubes);

  Future<void> initialize() async {
    final values = await Future.wait<Object>([
      preferences.readCurrentLevel(),
      preferences.readUnlockedLevel(),
      preferences.readSoundEnabled(),
      preferences.readHapticsEnabled(),
      preferences.readPatternsEnabled(),
    ]);
    final current = values[0] as int;
    unlockedLevel = (values[1] as int).clamp(1, 0x7fffffff).toInt();
    soundEnabled = values[2] as bool;
    hapticsEnabled = values[3] as bool;
    patternsEnabled = values[4] as bool;
    _loadLevel(current > 0 && current <= unlockedLevel ? current : unlockedLevel);
    _initialized = true;
    notifyListeners();
  }

  void loadLevel(int number) {
    if (number < 1 || number > unlockedLevel) return;
    _loadLevel(number);
    unawaited(preferences.saveProgress(current: number, unlocked: unlockedLevel));
    notifyListeners();
  }

  void _loadLevel(int number) {
    _level = _generator.generate(number);
    _tubes = _level.tubes;
    selectedTube = null;
    _extraTubeUsed = false;
    moveHistory.clear();
    _boardHistory.clear();
  }

  void tapTube(int index) {
    if (index < 0 || index >= _tubes.length || hasWon) return;
    if (selectedTube == null) {
      if (!_tubes[index].isEmpty) selectedTube = index;
      notifyListeners();
      return;
    }
    if (selectedTube == index) {
      selectedTube = null;
      notifyListeners();
      return;
    }

    final result = _rules.pour(_tubes, selectedTube!, index);
    if (result == null) {
      selectedTube = null;
      invalidTube = index;
      invalidMoveToken++;
      notifyListeners();
      return;
    }

    _boardHistory.add(_tubes);
    moveHistory.add(result.action);
    _tubes = result.tubes;
    selectedTube = null;
    if (hasWon) {
      unlockedLevel = unlockedLevel < _level.number + 1
          ? _level.number + 1
          : unlockedLevel;
      unawaited(preferences.saveProgress(
        current: _level.number + 1,
        unlocked: unlockedLevel,
      ));
    }
    notifyListeners();
  }

  void undo() {
    if (!canUndo) return;
    _tubes = _boardHistory.removeLast();
    moveHistory.removeLast();
    selectedTube = null;
    notifyListeners();
  }

  void restart() {
    _tubes = _level.initialTubes;
    moveHistory.clear();
    _boardHistory.clear();
    selectedTube = null;
    _extraTubeUsed = false;
    notifyListeners();
  }

  void addExtraTube() {
    if (!canAddExtraTube) return;
    _extraTubeUsed = true;
    _tubes = List.unmodifiable([
      ..._tubes,
      Tube(capacity: _level.capacity, layers: const []),
    ]);
    selectedTube = null;
    notifyListeners();
  }

  void nextLevel() {
    loadLevel(_level.number + 1);
  }

  void setSoundEnabled(bool value) {
    soundEnabled = value;
    unawaited(preferences.savePreference(preferences.soundKey, value));
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    hapticsEnabled = value;
    unawaited(preferences.savePreference(preferences.hapticsKey, value));
    notifyListeners();
  }

  void setPatternsEnabled(bool value) {
    patternsEnabled = value;
    unawaited(preferences.savePreference(preferences.patternsKey, value));
    notifyListeners();
  }
}
