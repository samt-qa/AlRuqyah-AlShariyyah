import 'package:flutter/foundation.dart';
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

  /// Every stored key; used by backup to export app data generically.
  Set<String> get keys => _prefs.getKeys();

  /// Raw value of [key] (String, bool, int, double or `List<String>`), or null.
  Object? read(String key) => _prefs.get(key);

  /// Writes a raw value of one of the types returned by [read].
  Future<void> write(String key, Object value) => switch (value) {
        final String v => _prefs.setString(key, v),
        final bool v => _prefs.setBool(key, v),
        final int v => _prefs.setInt(key, v),
        final double v => _prefs.setDouble(key, v),
        final List<String> v => _prefs.setStringList(key, v),
        _ => throw ArgumentError.value(value, key, 'Unsupported preference type'),
      };

  final _revision = ValueNotifier(0);

  /// Bumped when the whole data set is replaced (backup restore). The app keys its provider
  /// tree on it, so every controller is recreated and re-reads storage.
  ValueListenable<int> get revision => _revision;

  void markReplaced() => _revision.value++;
}
