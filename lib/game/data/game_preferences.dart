import 'package:shared_preferences/shared_preferences.dart';

class GamePreferences {
  static const _currentLevelKey = 'current_level';
  static const _unlockedLevelKey = 'unlocked_level';
  static const _soundKey = 'sound_enabled';
  static const _hapticsKey = 'haptics_enabled';
  static const _patternsKey = 'patterns_enabled';

  Future<int> readCurrentLevel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_currentLevelKey) ?? 1;
  }

  Future<int> readUnlockedLevel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_unlockedLevelKey) ?? 1;
  }

  Future<bool> readSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundKey) ?? true;
  }

  Future<bool> readHapticsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hapticsKey) ?? true;
  }

  Future<bool> readPatternsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_patternsKey) ?? false;
  }

  Future<void> saveProgress({required int current, required int unlocked}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentLevelKey, current);
    await prefs.setInt(_unlockedLevelKey, unlocked);
  }

  Future<void> savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  String get soundKey => _soundKey;
  String get hapticsKey => _hapticsKey;
  String get patternsKey => _patternsKey;
}
