import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../data/models/item_key.dart';
import '../../data/storage/preferences_store.dart';

/// Today's repetition counts for athkar that are said several times (3, 7, 100…).
///
/// Counts are persisted so leaving the reader doesn't lose them, but they belong to the
/// current day only: the first access on a new day starts every counter from zero again.
class RepeatCounterController extends ChangeNotifier {
  RepeatCounterController(this._store, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _kDay = 'athkarCounter.day';
  static const _kCounts = 'athkarCounter.counts';

  final PreferencesStore _store;
  final DateTime Function() _clock;

  String? _day;
  Map<String, int>? _counts;

  String get _today {
    final now = _clock();
    return '${now.year}-${now.month}-${now.day}';
  }

  /// The counts of today, loaded lazily and dropped when the stored day is not today.
  Map<String, int> get _current {
    final today = _today;
    if (_counts == null) {
      _day = _store.getString(_kDay);
      _counts = _day == today ? _decode(_store.getStringList(_kCounts)) : {};
    }
    if (_day != today) {
      _day = today;
      _counts!.clear();
    }
    return _counts!;
  }

  int count(ItemKey key) => _current[key.id] ?? 0;

  /// Handles a tap on a repeated dhikr of [target] repetitions whose read state is [isRead].
  ///
  /// Returns true when the tap should toggle the read state: the count just reached [target]
  /// (the item becomes read), or the item was already read (it is un-marked and its count restarts).
  bool advance(ItemKey key, int target, {required bool isRead}) {
    if (isRead) {
      reset(key);
      return true;
    }
    final next = math.min(count(key) + 1, target);
    _set(key, next);
    return next >= target;
  }

  void reset(ItemKey key) {
    if (count(key) != 0) _set(key, 0);
  }

  void _set(ItemKey key, int value) {
    final counts = _current;
    value == 0 ? counts.remove(key.id) : counts[key.id] = value;
    notifyListeners();
    _store.setString(_kDay, _day!);
    _store.setStringList(_kCounts, [for (final e in counts.entries) '${e.key}=${e.value}']);
  }

  static Map<String, int> _decode(List<String> raw) => {
        for (final entry in raw)
          if (entry.split('=') case [final id, final value] when int.tryParse(value) != null) id: int.parse(value),
      };
}
