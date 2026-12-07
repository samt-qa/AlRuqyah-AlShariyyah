import '../../core/theme/app_theme.dart';

/// Typefaces offered for the Quran text. Both fully cover the Uthmani script used in
/// the bundled data (ٱ, sukun ۡ, waqf marks ۖ ۗ, dagger alif ـٰ, ﴿ ﴾…).
/// Persisted by [name]; never rename a value.
enum QuranFont {
  /// Amiri Quran (SIL OFL) — the classic Naskh Mushaf look.
  amiriQuran(AppFonts.quran),

  /// Scheherazade New by SIL (SIL OFL) — rounder, very legible at small sizes.
  scheherazade('ScheherazadeNew');

  const QuranFont(this.family);

  /// Font family as registered in pubspec.yaml.
  final String family;
}
