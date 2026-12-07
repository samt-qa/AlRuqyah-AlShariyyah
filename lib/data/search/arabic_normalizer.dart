final _marks = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');
final _alef = RegExp('[ٱأإآٲٳ]');
final _spaces = RegExp(r'\s+');

/// Normalizes Arabic text for matching: strips tashkeel and Quranic marks,
/// unifies letter variants and collapses whitespace.
String normalizeArabic(String input) => input
    .replaceAll(_marks, '')
    .replaceAll(_alef, 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll(_spaces, ' ')
    .trim();

extension ArabicNormalize on String {
  String get normalizedArabic => normalizeArabic(this);
}
