import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/storage/preferences_store.dart';
import 'package:ruqya/features/progress/progress_controller.dart';
import 'package:ruqya/features/streaks/activity_log.dart';
import 'package:ruqya/features/streaks/streaks_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

ActivityLog _logOf(List<DayKey> days) => ActivityLog({for (final d in days) d: 1});

void main() {
  group('DayKey', () {
    test('formats and parses yyyy-MM-dd', () {
      const day = DayKey(2026, 3, 5);
      expect(day.toString(), '2026-03-05');
      expect(DayKey.tryParse('2026-03-05'), day);
      expect(DayKey.tryParse('2026-3'), isNull);
      expect(DayKey.tryParse('a-b-c'), isNull);
    });

    test('uses wall-clock fields regardless of the time of day', () {
      expect(DayKey.fromDate(DateTime(2026, 12, 7, 0, 0)), DayKey.fromDate(DateTime(2026, 12, 7, 23, 59, 59)));
      // A UTC instant keeps its own calendar date, not the machine's local one.
      expect(DayKey.fromDate(DateTime.utc(2026, 12, 7, 23, 30)), const DayKey(2026, 12, 7));
    });

    test('day arithmetic crosses month, year and DST boundaries by exactly one day', () {
      expect(const DayKey(2026, 12, 31).addDays(1), const DayKey(2027, 1, 1));
      expect(const DayKey(2028, 3, 1).addDays(-1), const DayKey(2028, 2, 29));
      // Around European / US daylight-saving switches.
      expect(const DayKey(2026, 3, 29).ordinal - const DayKey(2026, 3, 28).ordinal, 1);
      expect(const DayKey(2026, 11, 2).ordinal - const DayKey(2026, 11, 1).ordinal, 1);
      expect(DayKey.tryParse('2026-02-30'), const DayKey(2026, 3, 2));
    });
  });

  group('ActivityLog streaks', () {
    const today = DayKey(2026, 12, 7);

    test('empty log has no streaks', () {
      expect(ActivityLog().currentStreak(today), 0);
      expect(ActivityLog().longestStreak(), 0);
    });

    test('counts consecutive days ending today', () {
      final log = _logOf([today, today.addDays(-1), today.addDays(-2)]);
      expect(log.currentStreak(today), 3);
    });

    test('a streak ending yesterday is still alive today', () {
      final log = _logOf([today.addDays(-1), today.addDays(-2)]);
      expect(log.currentStreak(today), 2);
    });

    test('a gap of a full day breaks the current streak', () {
      final log = _logOf([today.addDays(-2), today.addDays(-3)]);
      expect(log.currentStreak(today), 0);
      final withToday = _logOf([today, today.addDays(-2), today.addDays(-3)]);
      expect(withToday.currentStreak(today), 1);
    });

    test('longest streak picks the longest run across gaps', () {
      final log = _logOf([
        const DayKey(2026, 1, 30),
        const DayKey(2026, 1, 31),
        const DayKey(2026, 2, 1),
        const DayKey(2026, 2, 2),
        const DayKey(2026, 2, 10),
        today,
      ]);
      expect(log.longestStreak(), 4);
      expect(log.currentStreak(today), 1);
    });

    test('a day falling back to zero reads is no longer active', () {
      final log = ActivityLog()..add(today, 1);
      expect(log.isActive(today), isTrue);
      log.add(today, -1);
      expect(log.isActive(today), isFalse);
    });

    test('round-trips through JSON and ignores malformed entries', () {
      final log = ActivityLog.fromJson({'2026-12-06': 2, '2026-12-07': 1, 'bad': 3, '2026-12-05': 0});
      expect(log.countOn(const DayKey(2026, 12, 6)), 2);
      expect(log.isActive(const DayKey(2026, 12, 5)), isFalse);
      expect(ActivityLog.fromJson(log.toJson()).toJson(), log.toJson());
    });

    test('lastDays lists the window oldest first', () {
      expect(ActivityLog.lastDays(today, 3), [today.addDays(-2), today.addDays(-1), today]);
    });
  });

  group('StreaksController', () {
    late PreferencesStore store;
    late ProgressController progress;
    var now = DateTime(2026, 12, 7, 9);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      store = await PreferencesStore.open();
      progress = ProgressController(store);
      now = DateTime(2026, 12, 7, 9);
    });

    StreaksController create() => StreaksController(store, clock: () => now)..attach(progress);

    test('records a day when an item is marked read and undoes it on unmark', () {
      final streaks = create();
      const item = ItemKey(volumeId: 27, section: 0, block: 1);

      progress.setRead(item, read: true);
      expect(streaks.todayCount, 1);
      expect(streaks.currentStreak, 1);
      expect(streaks.readTodayIn(27), 1);
      expect(streaks.readTodayIn(26), 0);

      progress.setRead(item, read: false);
      expect(streaks.todayCount, 0);
      expect(streaks.currentStreak, 0);
    });

    test('today\'s items reset at midnight and the log persists', () {
      final streaks = create();
      progress.setRead(const ItemKey(volumeId: 27, section: 0, block: 1), read: true);

      now = DateTime(2026, 12, 8, 0, 5);
      expect(streaks.readTodayIn(27), 0);
      progress.setRead(const ItemKey(volumeId: 27, section: 0, block: 2), read: true);
      expect(streaks.currentStreak, 2);
      streaks.dispose();

      final reloaded = StreaksController(store, clock: () => now);
      expect(reloaded.currentStreak, 2);
      expect(reloaded.longestStreak, 2);
      expect(reloaded.readTodayIn(27), 1);
    });
  });
}
