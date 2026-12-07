import '../search/arabic_normalizer.dart';

/// Canonical surah index: the 114 surah names in Mushaf order (index + 1 = surah number),
/// spelled as they appear in the content data (without the «سورة» prefix).
///
/// Single source of truth for surah numbers — also parsed by `tool/fetch_tafsir.py`.
abstract final class SurahIndex {
  static const names = <String>[
    'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف', 'الأنفال', //
    'التوبة', 'يونس', 'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر', 'النحل', //
    'الإسراء', 'الكهف', 'مريم', 'طه', 'الأنبياء', 'الحج', 'المؤمنون', 'النور', //
    'الفرقان', 'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم', 'لقمان', 'السجدة', //
    'الأحزاب', 'سبأ', 'فاطر', 'يس', 'الصافات', 'ص', 'الزمر', 'غافر', //
    'فصلت', 'الشورى', 'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد', 'الفتح', //
    'الحجرات', 'ق', 'الذاريات', 'الطور', 'النجم', 'القمر', 'الرحمن', 'الواقعة', //
    'الحديد', 'المجادلة', 'الحشر', 'الممتحنة', 'الصف', 'الجمعة', 'المنافقون', 'التغابن', //
    'الطلاق', 'التحريم', 'الملك', 'القلم', 'الحاقة', 'المعارج', 'نوح', 'الجن', //
    'المزمل', 'المدثر', 'القيامة', 'الإنسان', 'المرسلات', 'النبأ', 'النازعات', 'عبس', //
    'التكوير', 'الانفطار', 'المطففين', 'الانشقاق', 'البروج', 'الطارق', 'الأعلى', 'الغاشية', //
    'الفجر', 'البلد', 'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين', 'العلق', //
    'القدر', 'البينة', 'الزلزلة', 'العاديات', 'القارعة', 'التكاثر', 'العصر', 'الهمزة', //
    'الفيل', 'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر', 'المسد', 'الإخلاص', //
    'الفلق', 'الناس',
  ];

  static const count = 114;

  static final _prefix = normalizeArabic('سورة ');

  /// Common alternative names (normalized via [_key]).
  static const _aliases = {
    'الانشراح': 94,
    'الدهر': 76,
    'تبارك': 67,
    'المؤمن': 40,
    'حم السجدة': 41,
    'اللهب': 111,
    'بني إسرائيل': 17,
  };

  static final Map<String, int> _byName = {
    for (final (i, name) in names.indexed) _key(name): i + 1,
    for (final MapEntry(:key, :value) in _aliases.entries) _key(key): value,
  };

  /// Surah number (1–114) for a name such as «سورة البقرة» or «البقرة»; null if unknown.
  /// Tolerant to tashkeel and hamza/alef spelling variants.
  static int? numberOf(String name) => _byName[_key(name)];

  /// Arabic name (without prefix) of surah [number], 1-based.
  static String nameOf(int number) {
    RangeError.checkValueInInterval(number, 1, count, 'number');
    return names[number - 1];
  }

  static String _key(String name) {
    var n = normalizeArabic(name);
    if (n.startsWith(_prefix)) n = n.substring(_prefix.length).trim();
    return n;
  }
}
