import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/storage/preferences_store.dart';
import 'package:ruqya/features/reminders/reminder_notifications.dart';
import 'package:ruqya/features/reminders/reminders_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _FakeScheduler implements ReminderScheduler {
  bool allow = true;
  final scheduled = <int, Reminder>{};

  @override
  Future<bool> requestPermission() async => allow;

  @override
  Future<void> schedule(Reminder reminder) async => scheduled[reminder.id] = reminder;

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}

void main() {
  setUpAll(tz_data.initializeTimeZones);

  final morning = Reminder.presets.first;

  group('Reminder.nextOccurrence', () {
    test('later today when the time has not passed yet', () {
      final riyadh = tz.getLocation('Asia/Riyadh');
      final next = morning.nextOccurrence(tz.TZDateTime(riyadh, 2026, 12, 7, 5, 30));
      expect(next, tz.TZDateTime(riyadh, 2026, 12, 7, 6));
    });

    test('tomorrow when the time has passed or is exactly now', () {
      final riyadh = tz.getLocation('Asia/Riyadh');
      expect(morning.nextOccurrence(tz.TZDateTime(riyadh, 2026, 12, 7, 6)), tz.TZDateTime(riyadh, 2026, 12, 8, 6));
      expect(
        morning.nextOccurrence(tz.TZDateTime(riyadh, 2026, 12, 31, 23)),
        tz.TZDateTime(riyadh, 2027, 1, 1, 6),
      );
    });

    test('keeps the local wall-clock time across a daylight-saving change', () {
      final london = tz.getLocation('Europe/London');
      // Clocks go forward on 29 March 2026.
      final next = morning.nextOccurrence(tz.TZDateTime(london, 2026, 3, 28, 22));
      expect((next.day, next.hour, next.minute), (29, 6, 0));
      expect(next.timeZoneOffset, const Duration(hours: 1));
    });
  });

  group('Reminder model', () {
    test('presets open the intended volumes', () {
      expect({for (final r in Reminder.presets) r.title: r.volumeId}, {
        'أذكار الصباح': 27,
        'أذكار المساء': 27,
        'رقية قبل النوم': 26,
        'الرقية الشرعية اليومية': 1,
      });
      expect(Reminder.presets.every((r) => r.isPreset && !r.enabled), isTrue);
    });

    test('payload round-trips to the volume id', () {
      expect(Reminder.volumeFromPayload(morning.payload), 27);
      expect(Reminder.volumeFromPayload('other'), isNull);
      expect(Reminder.volumeFromPayload(null), isNull);
    });

    test('decodeAll restores overrides, keeps presets and custom reminders, drops junk', () {
      final custom = Reminder(id: 100, volumeId: 8, title: 'آيات العين', hour: 9, minute: 15, enabled: true);
      final decoded = Reminder.decodeAll(jsonDecode(jsonEncode([
        morning.copyWith(hour: 5, minute: 45, enabled: true).toJson(),
        custom.toJson(),
        {'id': 101, 'hour': 3},
        'junk',
      ])) as List<dynamic>);

      expect(decoded.length, Reminder.presets.length + 1);
      expect((decoded.first.hour, decoded.first.minute, decoded.first.enabled), (5, 45, true));
      expect(decoded.first.body, morning.body);
      expect(decoded[1].enabled, isFalse);
      final restored = decoded.last;
      expect((restored.id, restored.volumeId, restored.title, restored.hour, restored.enabled), (100, 8, 'آيات العين', 9, true));
    });
  });

  group('RemindersController', () {
    late PreferencesStore store;
    late _FakeScheduler scheduler;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      store = await PreferencesStore.open();
      scheduler = _FakeScheduler();
    });

    test('enabling schedules, disabling cancels, and state persists', () async {
      final controller = RemindersController(store, scheduler);
      expect(await controller.setEnabled(morning, true), isTrue);
      expect(scheduler.scheduled.keys, [morning.id]);

      controller.setTime(controller.reminders.first, hour: 7, minute: 30);
      expect(scheduler.scheduled[morning.id]!.minutesOfDay, 7 * 60 + 30);

      final reloaded = RemindersController(store, _FakeScheduler());
      expect(reloaded.active.single.minutesOfDay, 7 * 60 + 30);

      await controller.setEnabled(controller.reminders.first, false);
      expect(scheduler.scheduled, isEmpty);
    });

    test('a denied permission leaves the reminder off', () async {
      scheduler.allow = false;
      final controller = RemindersController(store, scheduler);
      expect(await controller.setEnabled(morning, true), isFalse);
      expect(controller.active, isEmpty);
      expect(await controller.addCustom(volumeId: 8, title: 'x', hour: 1, minute: 0), isFalse);
      expect(controller.reminders.length, Reminder.presets.length);
    });

    test('custom reminders get fresh ids, sort by time and can be removed', () async {
      final controller = RemindersController(store, scheduler);
      await controller.addCustom(volumeId: 8, title: 'أ', hour: 21, minute: 0);
      await controller.addCustom(volumeId: 9, title: 'ب', hour: 4, minute: 0);
      expect(controller.active.map((r) => r.id), [101, 100]);

      controller.remove(controller.reminders.last);
      expect(controller.reminders.map((r) => r.id), [1, 2, 3, 4, 100]);
      expect(scheduler.scheduled.keys, [100]);

      controller.remove(morning);
      expect(controller.reminders.length, 5, reason: 'presets cannot be removed');
    });
  });
}
