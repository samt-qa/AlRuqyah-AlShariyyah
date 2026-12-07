import 'package:flutter/foundation.dart';

enum SectionKind { quran, hadith, dua, guidance }

@immutable
class Ayah {
  const Ayah({required this.number, required this.text});

  final int number;
  final String text;
}

/// A content block inside a section. Sealed so the reader can switch exhaustively.
@immutable
sealed class ContentBlock {
  const ContentBlock();

  factory ContentBlock.fromJson(Map<String, dynamic> json) {
    return switch (json['type']) {
      'quran' => QuranBlock(
          surah: json['surah'] as String,
          range: json['range'] as String,
          ayat: (json['ayat'] as List)
              .map((a) => Ayah(number: a['n'] as int, text: a['text'] as String))
              .toList(growable: false),
        ),
      'hadith' || 'dua' => AtharBlock(
          text: json['text'] as String,
          source: json['source'] as String?,
          note: json['note'] as String?,
          isProphetic: json['type'] == 'hadith',
          repeat: json['repeat'] as int? ?? 1,
        ),
      'note' => TextBlock(json['text'] as String, isNote: true),
      _ => TextBlock(json['text'] as String),
    };
  }
}

final class QuranBlock extends ContentBlock {
  const QuranBlock({required this.surah, required this.range, required this.ayat});

  final String surah;
  final String range;
  final List<Ayah> ayat;
}

/// A hadith or supplication (markable as read).
final class AtharBlock extends ContentBlock {
  const AtharBlock({required this.text, required this.isProphetic, this.source, this.note, this.repeat = 1});

  final String text;
  final String? source;
  final String? note;
  final bool isProphetic;

  /// How many times the dhikr is said (e.g. 3, 7, 100); 1 when the source states no count.
  final int repeat;
}

final class TextBlock extends ContentBlock {
  const TextBlock(this.text, {this.isNote = false});

  final String text;
  final bool isNote;
}

@immutable
class VolumeSection {
  const VolumeSection({required this.kind, required this.title, required this.blocks, this.note});

  factory VolumeSection.fromJson(Map<String, dynamic> json) => VolumeSection(
        kind: SectionKind.values.byName(json['kind'] as String),
        title: json['title'] as String,
        note: json['note'] as String?,
        blocks: (json['blocks'] as List)
            .map((b) => ContentBlock.fromJson(b as Map<String, dynamic>))
            .toList(growable: false),
      );

  final SectionKind kind;
  final String title;
  final String? note;
  final List<ContentBlock> blocks;
}

@immutable
class Volume {
  const Volume({
    required this.id,
    required this.title,
    required this.description,
    required this.sections,
    this.intro,
  });

  factory Volume.fromJson(Map<String, dynamic> json) => Volume(
        id: json['id'] as int,
        title: json['title'] as String,
        description: json['description'] as String,
        intro: json['intro'] as String?,
        sections: (json['sections'] as List)
            .map((s) => VolumeSection.fromJson(s as Map<String, dynamic>))
            .toList(growable: false),
      );

  final int id;
  final String title;
  final String description;
  final String? intro;
  final List<VolumeSection> sections;
}
