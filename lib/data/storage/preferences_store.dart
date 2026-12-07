import 'package:shared_preferences/shared_preferences.dart';

/// Thin typed wrapper over [SharedPreferences] so controllers never touch raw keys.
class PreferencesStore {
  PreferencesStore(this._prefs);

  static Future<PreferencesStore> open() async =>
      PreferencesStore(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  String? getString(String key) => _prefs.getString(key);
  double? getDouble(String key) => _prefs.getDouble(key);
  bool? getBool(String key) => _prefs.getBool(key);
  int? getInt(String key) => _prefs.getInt(key);
  List<String> getStringList(String key) => _prefs.getStringList(key) ?? const [];

  Future<void> setString(String key, String value) => _prefs.setString(key, value);
  Future<void> setDouble(String key, double value) => _prefs.setDouble(key, value);
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);
  Future<void> setStringList(String key, List<String> value) => _prefs.setStringList(key, value);
  Future<void> remove(String key) => _prefs.remove(key);
}
