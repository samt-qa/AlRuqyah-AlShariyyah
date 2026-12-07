import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../data/storage/preferences_store.dart';
import 'reminder.dart';
import 'reminder_notifications.dart';

export 'reminder.dart';

/// The user's reminders (presets + custom), persisted and kept in sync with the system schedule.
class RemindersController extends ChangeNotifier {
  RemindersController(this._store, this._scheduler) : _reminders = _load(_store) {
    // Re-register on every start: keeps the schedule correct after a time-zone change or update.
    for (final reminder in _reminders) {
      _sync(reminder);
    }
  }

  static const _kReminders = 'reminders.v1';

  final PreferencesStore _store;
  final ReminderScheduler _scheduler;
  List<Reminder> _reminders;

  /// Presets first, then custom reminders, each group in the order they were added.
  List<Reminder> get reminders => List.unmodifiable(_reminders);

  /// Enabled reminders by time of day.
  List<Reminder> get active =>
      _reminders.where((r) => r.enabled).toList()..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));

  /// Turns [reminder] on or off. Returns false when notifications were not permitted.
  Future<bool> setEnabled(Reminder reminder, bool enabled) async {
    if (enabled && !await _scheduler.requestPermission()) return false;
    _replace(reminder.copyWith(enabled: enabled));
    return true;
  }

  void setTime(Reminder reminder, {required int hour, required int minute}) =>
      _replace(reminder.copyWith(hour: hour, minute: minute));

  /// Adds an enabled custom reminder. Returns false when notifications were not permitted.
  Future<bool> addCustom({required int volumeId, required String title, required int hour, required int minute}) async {
    if (!await _scheduler.requestPermission()) return false;
    final id = _reminders.fold(Reminder.firstCustomId - 1, (max, r) => r.id > max ? r.id : max) + 1;
    _reminders = [
      ..._reminders,
      Reminder(id: id, volumeId: volumeId, title: title, hour: hour, minute: minute, enabled: true),
    ];
    _commit(_reminders.last);
    return true;
  }

  void remove(Reminder reminder) {
    if (reminder.isPreset) return;
    _reminders = [..._reminders.where((r) => r.id != reminder.id)];
    _scheduler.cancel(reminder.id);
    _save();
  }

  void _replace(Reminder updated) {
    _reminders = [for (final r in _reminders) r.id == updated.id ? updated : r];
    _commit(updated);
  }

  void _commit(Reminder changed) {
    _sync(changed);
    _save();
  }

  void _save() {
    notifyListeners();
    _store.setString(_kReminders, jsonEncode([for (final r in _reminders) r.toJson()]));
  }

  void _sync(Reminder reminder) =>
      reminder.enabled ? _scheduler.schedule(reminder) : _scheduler.cancel(reminder.id);

  static List<Reminder> _load(PreferencesStore store) {
    final raw = store.getString(_kReminders);
    if (raw == null) return [...Reminder.presets];
    try {
      return Reminder.decodeAll(jsonDecode(raw) as List<dynamic>);
    } on FormatException {
      return [...Reminder.presets];
    }
  }
}
