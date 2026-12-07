import 'package:flutter/foundation.dart';

/// Daily window during which the dark theme is forced, e.g. 19:00 → 05:00.
///
/// Times are stored as minutes since midnight so the model stays pure (no Flutter
/// widgets types) and trivially persistable. A window whose [start] is after its
/// [end] wraps around midnight.
@immutable
class NightSchedule {
  const NightSchedule({required this.enabled, required this.start, required this.end})
      : assert(start >= 0 && start < minutesPerDay),
        assert(end >= 0 && end < minutesPerDay);

  static const minutesPerDay = 24 * 60;

  /// 19:00 → 05:00, switched off until the user opts in.
  static const fallback = NightSchedule(enabled: false, start: 19 * 60, end: 5 * 60);

  final bool enabled;

  /// Minutes since midnight at which the dark theme starts.
  final int start;

  /// Minutes since midnight at which the dark theme ends (exclusive).
  final int end;

  /// Whether [time] falls inside the window, regardless of [enabled].
  /// An empty window ([start] == [end]) never matches.
  bool contains(DateTime time) {
    final minute = time.hour * 60 + time.minute;
    if (start == end) return false;
    return start < end
        ? minute >= start && minute < end
        : minute >= start || minute < end; // Wraps around midnight.
  }

  /// Whether the dark theme should be forced at [time].
  bool isNightAt(DateTime time) => enabled && contains(time);

  /// The first local instant strictly after [time] at which [isNightAt] may flip,
  /// or null when the schedule is off or empty.
  DateTime? nextBoundaryAfter(DateTime time) {
    if (!enabled || start == end) return null;
    DateTime? best;
    for (final minute in [start, end]) {
      var candidate = DateTime(time.year, time.month, time.day, minute ~/ 60, minute % 60);
      if (!candidate.isAfter(time)) {
        candidate = DateTime(time.year, time.month, time.day + 1, minute ~/ 60, minute % 60);
      }
      if (best == null || candidate.isBefore(best)) best = candidate;
    }
    return best;
  }

  NightSchedule copyWith({bool? enabled, int? start, int? end}) => NightSchedule(
        enabled: enabled ?? this.enabled,
        start: start ?? this.start,
        end: end ?? this.end,
      );

  @override
  bool operator ==(Object other) =>
      other is NightSchedule && other.enabled == enabled && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(enabled, start, end);
}
