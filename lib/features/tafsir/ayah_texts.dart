import 'package:material_ui/material_ui.dart';

import '../../data/models/volume.dart';
import '../../data/quran/surah_index.dart';
import 'tafsir_strings.dart';

/// A bundled per-ayah text source (asset `assets/tafsir/<id>.json`).
mixin AyahTextSource {
  String get id;

  String get assetPath => 'assets/tafsir/$id.json';
}

/// Arabic tafsir books bundled with the app.
enum TafsirSource with AyahTextSource {
  muyassar('muyassar', TafsirStrings.muyassar),
  saadi('saadi', TafsirStrings.saadi);

  const TafsirSource(this.id, this.label);

  @override
  final String id;
  final String label;
}

/// Translations of the meanings (QuranEnc). [none] hides them.
enum MeaningsLanguage with AyahTextSource {
  none('', TafsirStrings.none, TextDirection.rtl),
  english('translation_en', 'English', TextDirection.ltr),
  urdu('translation_ur', 'اردو', TextDirection.rtl),
  indonesian('translation_id', 'Indonesia', TextDirection.ltr),
  french('translation_fr', 'Français', TextDirection.ltr);

  const MeaningsLanguage(this.id, this.label, this.direction);

  @override
  final String id;
  final String label;
  final TextDirection direction;

  bool get isEnabled => this != none;
}

/// "S:A" key used by the bundled files, e.g. `2:255`.
String ayahKey(int surah, int ayah) => '$surah:$ayah';

/// Keys of every ayah in [block]; empty when the surah name is unknown.
List<String> ayahKeysOf(QuranBlock block) {
  final surah = SurahIndex.numberOf(block.surah);
  if (surah == null) return const [];
  return [for (final ayah in block.ayat) ayahKey(surah, ayah.number)];
}

/// Consecutive ayat of a passage explained by one shared text; [start] indexes the passage's ayat.
typedef AyahGroup = ({int start, List<Ayah> ayat, String? text});

/// Parsed content of one bundled source.
///
/// Tafsir files may explain several ayat in one text: it is stored on the group's first ayah
/// (its anchor) and the other ayat point to it through `refs`.
@immutable
class AyahTexts {
  const AyahTexts({
    required this.title,
    required this.attribution,
    required this._ayat,
    this._refs = const {},
  });

  factory AyahTexts.fromJson(Map<String, dynamic> json) => AyahTexts(
        title: json['title'] as String? ?? '',
        attribution: json['attribution'] as String? ?? '',
        ayat: (json['ayat'] as Map<String, dynamic>).cast<String, String>(),
        refs: (json['refs'] as Map<String, dynamic>?)?.cast<String, String>() ?? const {},
      );

  final String title;
  final String attribution;
  final Map<String, String> _ayat;
  final Map<String, String> _refs;

  /// Text for the ayah [key] ("S:A"), following a shared-explanation reference if any.
  String? operator [](String key) => _ayat[anchorOf(key)];

  String? of(int surah, int ayah) => this[ayahKey(surah, ayah)];

  /// Key under which the text of [key] is stored.
  String anchorOf(String key) => _refs[key] ?? key;

  /// Text for each ayah of [block], in order (null where missing).
  List<String?> forPassage(QuranBlock block) {
    final keys = ayahKeysOf(block);
    return keys.isEmpty ? List.filled(block.ayat.length, null) : [for (final key in keys) this[key]];
  }

  /// Splits [block] into runs of consecutive ayat that share one text.
  List<AyahGroup> groupsOf(QuranBlock block) {
    final keys = ayahKeysOf(block);
    final groups = <AyahGroup>[];
    String? previous;
    for (final (i, ayah) in block.ayat.indexed) {
      final anchor = keys.isEmpty ? null : anchorOf(keys[i]);
      if (anchor != null && anchor == previous) {
        groups.last.ayat.add(ayah);
      } else {
        groups.add((start: i, ayat: [ayah], text: anchor == null ? null : _ayat[anchor]));
      }
      previous = anchor;
    }
    return groups;
  }
}
