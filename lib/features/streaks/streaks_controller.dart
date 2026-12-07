import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../data/storage/preferences_store.dart';
import '../progress/progress_controller.dart';
import 'activity_log.dart';

export 'activity_log.dart' show DayKey;

/// Keeps a calm record of the days the user read: a day counts once at least one item is marked
/// as read. Also remembers which items were read *today*, so daily plans can show today's share.
class StreaksController extends ChangeNotifier {
  StreaksController(this._store, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _log = _decodeLog(_store.getString(_kLog));
    final today = _decodeToday(_store.getString(_kToday));
    _itemsDay = today?.day;
    _todayItems = today?.items ?? <String>{};
  }

  static const _kLog = 'streaks.log.v1';
  static const _kToday = 'streaks.today.v1';

  final PreferencesStore _store;
  final DateTime Function() _clock;
  late final ActivityLog _log;
  DayKey? _itemsDay;
  late Set<String> _todayItems;
  ProgressController? _progress;

  DayKey get today => DayKey.fromDate(_clock());

  int get currentStreak => _log.currentStreak(today);

  int get longestStreak => _log.longestStreak();

  /// Items marked as read today.
  int get todayCount => _log.countOn(today);

  bool isActive(DayKey day) => _log.isActive(day);

  /// The last seven days, oldest first.
  List<DayKey> get week => ActivityLog.lastDays(today, 7);

  /// Items of [volumeId] marked as read today.
  int readTodayIn(int volumeId) => _itemsOfToday().where((id) => ItemKey.tryParse(id)?.volumeId == volumeId).length;

  /// Starts listening to [progress]; call once.
  void attach(ProgressController progress) {
    _progress = progress..addItemListener(_onItemChanged);
  }

  @override
  void dispose() {
    _progress?.removeItemListener(_onItemChanged);
    super.dispose();
  }

  void _onItemChanged(ItemKey key, bool read) {
    final items = _itemsOfToday();
    final changed = read ? items.add(key.id) : items.remove(key.id);
    if (!changed) return;
    _log.add(today, read ? 1 : -1);
    notifyListeners();
    _store.setString(_kLog, jsonEncode(_log.toJson()));
    _store.setString(_kToday, jsonEncode({'day': _itemsDay.toString(), 'items': items.toList()}));
  }

  /// Today's read items, cleared automatically when the date has moved on.
  Set<String> _itemsOfToday() {
    final now = today;
    if (_itemsDay != now) {
      _itemsDay = now;
      _todayItems = <String>{};
    }
    return _todayItems;
  }

  static ActivityLog _decodeLog(String? raw) {
    if (raw == null) return ActivityLog();
    try {
      return ActivityLog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return ActivityLog();
    }
  }

  static ({DayKey day, Set<String> items})? _decodeToday(String? raw) {
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final day = DayKey.tryParse(json['day'] as String);
      if (day == null) return null;
      return (day: day, items: (json['items'] as List).cast<String>().toSet());
    } on FormatException {
      return null;
    }
  }
}
