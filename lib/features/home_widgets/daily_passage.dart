import 'package:flutter/foundation.dart';

import '../../core/utils/arabic_numbers.dart';
import '../../data/models/volume.dart';
import 'home_widgets_strings.dart';

/// A short ayah or dhikr shown on the «آية اليوم / ذكر اليوم» home-screen widget.
@immutable
class DailyPassage {
  const DailyPassage({required this.volumeId, required this.isQuran, required this.text, required this.reference});

  final int volumeId;
  final bool isQuran;
  final String text;

  /// «سورة البقرة · الآية ١٨٦» for Quran, the hadith source (or volume title) for athkar.
  final String reference;

  String get label => isQuran ? HomeWidgetsStrings.ayahOfTheDay : HomeWidgetsStrings.dhikrOfTheDay;

  /// Shape read by DailyPassageWidgetProvider.kt — keep the keys in sync.
  Map<String, Object> toJson() => {'label': label, 'text': text, 'reference': reference, 'volume': volumeId};
}

/// Deterministic, date-based choice of the daily passage: the same day always yields
/// the same passage on every device, and consecutive days walk through the volumes.
abstract final class DailyPassagePicker {
  /// Longest text (in UTF-16 units, diacritics included) that fits the widget comfortably.
  static const maxLength = 170;

  /// Days since 1970-01-01 for the *local* calendar date of [date] (DST-proof).
  static int dayNumber(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(1970)).inDays;

  /// Volume featured on [date]; [volumeIds] must not be empty.
  static int volumeIdFor(DateTime date, List<int> volumeIds) => volumeIds[dayNumber(date) % volumeIds.length];

  /// Picks a short passage of [volume] for [date]. Quran on even days and athkar on odd
  /// days when the volume has both; falls back to the shortest item when none is short.
  static DailyPassage? pick(Volume volume, DateTime date, {required int volumeCount}) {
    final day = dayNumber(date);
    final all = _passages(volume).toList();
    if (all.isEmpty) return null;

    final short = all.where((p) => p.text.length <= maxLength).toList();
    if (short.isEmpty) return all.reduce((a, b) => a.text.length <= b.text.length ? a : b);

    final preferred = short.where((p) => p.isQuran == day.isEven).toList();
    final pool = preferred.isEmpty ? short : preferred;
    // Advances once per full cycle through the volumes, so a volume shows a new passage each visit.
    return pool[(day ~/ volumeCount) % pool.length];
  }

  static Iterable<DailyPassage> _passages(Volume volume) sync* {
    for (final section in volume.sections) {
      for (final block in section.blocks) {
        switch (block) {
          case QuranBlock(:final surah, :final range, :final ayat):
            yield DailyPassage(
              volumeId: volume.id,
              isQuran: true,
              text: ayat.map((a) => '${a.text} ﴿${a.number.toArabicDigits}﴾').join(' '),
              reference: '$surah · $range',
            );
          case AtharBlock(:final text, :final source):
            yield DailyPassage(volumeId: volume.id, isQuran: false, text: text, reference: source ?? volume.title);
          case TextBlock():
            break;
        }
      }
    }
  }
}
