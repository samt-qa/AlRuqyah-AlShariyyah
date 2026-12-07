import 'package:flutter/foundation.dart';

/// A calendar day, independent of clock time, UTC offsets and daylight-saving shifts.
///
/// Built from the *wall-clock* fields of a [DateTime] (local time for `DateTime.now()`), and all
/// arithmetic goes through UTC midnights, so a 23- or 25-hour day can never skip or repeat a key.
@immutable
class DayKey implements Comparable<DayKey> {
  const DayKey(this.year, this.month, this.day);

  factory DayKey.fromDate(DateTime date) => DayKey(date.year, date.month, date.day);

  /// Parses `yyyy-MM-dd`; returns null for malformed input.
  static DayKey? tryParse(String value) {
    final parts = value.split('-').map(int.tryParse).toList();
    if (parts.length != 3 || parts.contains(null)) return null;
    return DayKey.fromDate(DateTime.utc(parts[0]!, parts[1]!, parts[2]!));
  }

  final int year;
  final int month;
  final int day;

  DateTime get _utc => DateTime.utc(year, month, day);

  /// Days since the Unix epoch; consecutive days always differ by exactly 1.
  int get ordinal => _utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  /// [DateTime.monday] .. [DateTime.sunday].
  int get weekday => _utc.weekday;

  DayKey addDays(int days) => DayKey.fromDate(DateTime.utc(year, month, day + days));

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(DayKey other) => ordinal.compareTo(other.ordinal);

  @override
  bool operator ==(Object other) => other is DayKey && other.ordinal == ordinal;

  @override
  int get hashCode => ordinal.hashCode;
}

/// How many items the user marked as read on each day. A day with at least one is an active day.
class ActivityLog {
  ActivityLog([Map<DayKey, int>? counts]) : _counts = {...?counts};

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog({
        for (final MapEntry(:key, :value) in json.entries)
          if (DayKey.tryParse(key) case final day? when value is int && value > 0) day: value,
      });

  final Map<DayKey, int> _counts;

  Map<String, int> toJson() => {for (final e in _counts.entries) e.key.toString(): e.value};

  int countOn(DayKey day) => _counts[day] ?? 0;

  bool isActive(DayKey day) => countOn(day) > 0;

  /// Adds [delta] (may be negative) to [day]; a day falling to zero is no longer active.
  void add(DayKey day, int delta) {
    final next = countOn(day) + delta;
    if (next > 0) {
      _counts[day] = next;
    } else {
      _counts.remove(day);
    }
  }

  /// Consecutive active days ending today — or ending yesterday, since today is not over yet.
  int currentStreak(DayKey today) {
    var day = isActive(today) ? today : today.addDays(-1);
    var streak = 0;
    while (isActive(day)) {
      streak++;
      day = day.addDays(-1);
    }
    return streak;
  }

  /// The longest run of consecutive active days ever recorded.
  int longestStreak() {
    final ordinals = _counts.keys.map((d) => d.ordinal).toList()..sort();
    var longest = 0;
    var run = 0;
    for (final (i, ordinal) in ordinals.indexed) {
      run = i > 0 && ordinal == ordinals[i - 1] + 1 ? run + 1 : 1;
      if (run > longest) longest = run;
    }
    return longest;
  }

  /// The [count] days ending with [today], oldest first.
  static List<DayKey> lastDays(DayKey today, int count) =>
      [for (var i = count - 1; i >= 0; i--) today.addDays(-i)];
}
