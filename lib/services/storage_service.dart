import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static int getHighestLevel() => _prefs.getInt('high_level') ?? 1;

  static Future<void> setHighestLevel(int level) async {
    if (level > getHighestLevel()) await _prefs.setInt('high_level', level);
  }

  static bool getBool(String key, bool fallback) => _prefs.getBool(key) ?? fallback;
  static Future<void> setBool(String key, bool v) => _prefs.setBool(key, v);

  static int getInt(String key) => _prefs.getInt(key) ?? 0;
  static Future<void> addInt(String key, int v) => _prefs.setInt(key, getInt(key) + v);

  static double getDouble(String key, double fallback) => _prefs.getDouble(key) ?? fallback;
  static Future<void> setDouble(String key, double v) => _prefs.setDouble(key, v);

  static String getString(String key, String fallback) => _prefs.getString(key) ?? fallback;
  static Future<void> setString(String key, String v) => _prefs.setString(key, v);
  static Future<void> remove(String key) => _prefs.remove(key);

  static Future<void> resetProgress() async {
    for (final key in ['high_level', 'words_found', 'puzzles_solved']) {
      await _prefs.remove(key);
    }
  }
}
