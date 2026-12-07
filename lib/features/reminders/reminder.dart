import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminders_strings.dart';

/// A daily reminder that opens one volume. Presets ship with the app; users may add custom ones.
@immutable
class Reminder {
  const Reminder({
    required this.id,
    required this.volumeId,
    required this.title,
    required this.hour,
    required this.minute,
    this.presetBody,
    this.enabled = false,
  });

  /// Ids below this belong to presets; custom reminders are numbered from here.
  static const firstCustomId = 100;

  static const _morningEveningVolume = 27;
  static const _sleepVolume = 26;
  static const _comprehensiveRuqyaVolume = 1;

  static const presets = [
    Reminder(
      id: 1,
      volumeId: _morningEveningVolume,
      title: RemindersStrings.morningTitle,
      presetBody: RemindersStrings.morningBody,
      hour: 6,
      minute: 0,
    ),
    Reminder(
      id: 2,
      volumeId: _morningEveningVolume,
      title: RemindersStrings.eveningTitle,
      presetBody: RemindersStrings.eveningBody,
      hour: 17,
      minute: 0,
    ),
    Reminder(
      id: 3,
      volumeId: _sleepVolume,
      title: RemindersStrings.sleepTitle,
      presetBody: RemindersStrings.sleepBody,
      hour: 22,
      minute: 0,
    ),
    Reminder(
      id: 4,
      volumeId: _comprehensiveRuqyaVolume,
      title: RemindersStrings.dailyRuqyaTitle,
      presetBody: RemindersStrings.dailyRuqyaBody,
      hour: 20,
      minute: 0,
    ),
  ];

  /// Also used as the notification id.
  final int id;
  final int volumeId;
  final String title;
  final int hour;
  final int minute;
  final bool enabled;

  /// Hand-written text of a preset; custom reminders use a generic line.
  final String? presetBody;

  bool get isPreset => id < firstCustomId;

  String get body => presetBody ?? RemindersStrings.customBody(title);

  int get minutesOfDay => hour * 60 + minute;

  /// Notification payload; parsed back by [volumeFromPayload].
  String get payload => '$_payloadPrefix$volumeId';

  static const _payloadPrefix = 'volume:';

  static int? volumeFromPayload(String? payload) {
    if (payload == null || !payload.startsWith(_payloadPrefix)) return null;
    return int.tryParse(payload.substring(_payloadPrefix.length));
  }

  /// The first moment at [hour]:[minute] strictly after [now], in [now]'s time zone.
  /// Built from wall-clock fields, so daylight-saving changes keep the chosen local time.
  tz.TZDateTime nextOccurrence(tz.TZDateTime now) {
    var next = tz.TZDateTime(now.location, now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) {
      next = tz.TZDateTime(now.location, now.year, now.month, now.day + 1, hour, minute);
    }
    return next;
  }

  Reminder copyWith({int? hour, int? minute, bool? enabled}) => Reminder(
        id: id,
        volumeId: volumeId,
        title: title,
        presetBody: presetBody,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        enabled: enabled ?? this.enabled,
      );

  /// Presets persist only what the user can change, so their wording can improve with updates.
  Map<String, Object> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'enabled': enabled,
        if (!isPreset) ...{'volumeId': volumeId, 'title': title},
      };

  /// Restores saved reminders: every preset (with saved overrides) followed by valid custom ones.
  static List<Reminder> decodeAll(List<dynamic> json) {
    final saved = {
      for (final item in json.whereType<Map<String, dynamic>>())
        if (item['id'] case final int id) id: item,
    };
    Reminder restore(Reminder base, Map<String, dynamic> item) => base.copyWith(
          hour: _clampedInt(item['hour'], 23),
          minute: _clampedInt(item['minute'], 59),
          enabled: item['enabled'] as bool?,
        );

    return [
      for (final preset in presets) saved[preset.id] == null ? preset : restore(preset, saved[preset.id]!),
      for (final MapEntry(key: id, value: item) in saved.entries)
        if (id >= firstCustomId && item['volumeId'] is int && item['title'] is String)
          restore(
            Reminder(id: id, volumeId: item['volumeId'] as int, title: item['title'] as String, hour: 0, minute: 0),
            item,
          ),
    ];
  }

  static int? _clampedInt(Object? value, int max) => value is int ? value.clamp(0, max) : null;
}
