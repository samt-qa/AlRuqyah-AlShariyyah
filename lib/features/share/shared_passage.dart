import 'package:flutter/foundation.dart';

import '../../core/utils/arabic_numbers.dart';
import '../../data/models/volume.dart';
import 'share_strings.dart';

/// One run of a shared passage: an ayah (with its [number]) or a whole dhikr.
@immutable
class PassageSegment {
  const PassageSegment(this.text, {this.number});

  final String text;
  final int? number;
}

/// What gets shared from the reader: a Quran passage or a hadith / dua, with its attribution.
@immutable
class SharedPassage {
  const SharedPassage({
    required this.segments,
    required this.attribution,
    required this.isQuran,
    this.truncated = false,
  });

  factory SharedPassage.quran(QuranBlock block) => SharedPassage(
        segments: [for (final a in block.ayat) PassageSegment(a.text, number: a.number)],
        attribution: '${block.surah} • ${block.range}',
        isQuran: true,
      );

  factory SharedPassage.athar(AtharBlock block) => SharedPassage(
        segments: [PassageSegment(block.text)],
        attribution: block.source ?? '',
        isQuran: false,
      );

  /// Upper bound of characters drawn on a share image; longer passages are shortened.
  static const imageCharLimit = 1100;
  static const _ellipsis = '…';

  final List<PassageSegment> segments;

  /// Surah and ayah range, or the hadith source (may be empty).
  final String attribution;
  final bool isQuran;

  /// True when [fittedForImage] had to shorten the text.
  final bool truncated;

  int get length => segments.fold(0, (sum, s) => sum + s.text.length);

  /// The passage as plain text, followed by its attribution.
  String get plainText {
    final body = segments
        .map((s) => s.number == null ? s.text : '${s.text} ﴿${s.number!.toArabicDigits}﴾')
        .join(' ');
    return attribution.isEmpty ? body : '$body\n[$attribution]';
  }

  /// A version short enough to stay legible on one image.
  /// Quran passages keep whole ayat only (never a cut verse) and their range is re-labelled.
  SharedPassage fittedForImage({int maxChars = imageCharLimit}) {
    if (length <= maxChars) return this;
    if (isQuran) {
      final kept = <PassageSegment>[];
      var used = 0;
      for (final s in segments) {
        if (kept.isNotEmpty && used + s.text.length > maxChars) break;
        kept.add(s);
        used += s.text.length;
      }
      final surah = attribution.split(' • ').first;
      final first = kept.first.number!, last = kept.last.number!;
      final range = first == last
          ? '${ShareStrings.ayah} ${first.toArabicDigits}'
          : '${ShareStrings.ayat} ${first.toArabicDigits}–${last.toArabicDigits}';
      return SharedPassage(segments: kept, attribution: '$surah • $range', isQuran: true, truncated: true);
    }
    final text = segments.map((s) => s.text).join(' ');
    final cut = text.lastIndexOf(' ', maxChars);
    return SharedPassage(
      segments: [PassageSegment('${text.substring(0, cut > 0 ? cut : maxChars)} $_ellipsis')],
      attribution: attribution,
      isQuran: false,
      truncated: true,
    );
  }

  /// Text scale for the image so that short passages look generous and long ones still fit.
  double get imageTextScale => switch (length) {
        <= 160 => 1.15,
        <= 400 => 1.0,
        <= 700 => 0.88,
        _ => 0.78,
      };
}
