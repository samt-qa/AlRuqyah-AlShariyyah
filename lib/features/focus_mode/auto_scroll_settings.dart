import 'package:flutter/foundation.dart';

import '../../data/storage/preferences_store.dart';

/// The preferred auto-scroll speed of the focus mode, as a level on a fixed scale (persisted).
class AutoScrollSettings extends ChangeNotifier {
  AutoScrollSettings(this._store)
      : _level = (_store.getInt(_kLevel) ?? defaultLevel).clamp(0, speeds.length - 1);

  static const _kLevel = 'focus.autoScrollLevel';

  /// Scroll speeds in logical pixels per second, from a slow recitation pace to quick skimming.
  static const speeds = <double>[10, 15, 22, 30, 40, 54, 72];
  static const defaultLevel = 2;

  final PreferencesStore _store;
  int _level;

  int get level => _level;
  double get pixelsPerSecond => speeds[_level];
  bool get canSlowDown => _level > 0;
  bool get canSpeedUp => _level < speeds.length - 1;

  void slower() => _setLevel(_level - 1);
  void faster() => _setLevel(_level + 1);

  void _setLevel(int value) {
    final next = value.clamp(0, speeds.length - 1);
    if (next == _level) return;
    _level = next;
    notifyListeners();
    _store.setInt(_kLevel, next);
  }
}
