import 'package:material_ui/material_ui.dart';

/// Brand colors and reader-specific tokens not covered by [ColorScheme].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.gold,
    required this.readerSurface,
    required this.readerText,
    required this.readSurface,
    required this.readAccent,
    required this.cardBorder,
    required this.scrollProgress,
  });

  /// Ornament / ayah-number color.
  final Color gold;

  /// Background of an unread ayah card.
  final Color readerSurface;

  /// Quran and athkar text color.
  final Color readerText;

  /// Background of an item marked as read.
  final Color readSurface;

  /// Check icon / border of an item marked as read.
  final Color readAccent;

  final Color cardBorder;

  /// Soft red reading-position bar in the reader.
  final Color scrollProgress;

  static const light = AppPalette(
    gold: Color(0xFFB08A3E),
    readerSurface: Color(0xFFFFFFFF),
    readerText: Color(0xFF1F2A27),
    readSurface: Color(0xFFE3F1EA),
    readAccent: Color(0xFF2E7D5B),
    cardBorder: Color(0xFFE4E8E4),
    scrollProgress: Color(0xFFE88E8E),
  );

  static const dark = AppPalette(
    gold: Color(0xFFD9B66A),
    readerSurface: Color(0xFF18201E),
    readerText: Color(0xFFE8ECE9),
    readSurface: Color(0xFF173528),
    readAccent: Color(0xFF6FCF9F),
    cardBorder: Color(0xFF26302D),
    scrollProgress: Color(0xFFD98A8A),
  );

  /// Warm, low-contrast "paper" palette for long reading sessions.
  static const reading = AppPalette(
    gold: Color(0xFF9C7430),
    readerSurface: Color(0xFFFBF4E4),
    readerText: Color(0xFF3B2F1E),
    readSurface: Color(0xFFE9E2C4),
    readAccent: Color(0xFF6B7A2E),
    cardBorder: Color(0xFFE6D9BB),
    scrollProgress: Color(0xFFD99186),
  );

  @override
  AppPalette copyWith({
    Color? gold,
    Color? readerSurface,
    Color? readerText,
    Color? readSurface,
    Color? readAccent,
    Color? cardBorder,
    Color? scrollProgress,
  }) {
    return AppPalette(
      gold: gold ?? this.gold,
      readerSurface: readerSurface ?? this.readerSurface,
      readerText: readerText ?? this.readerText,
      readSurface: readSurface ?? this.readSurface,
      readAccent: readAccent ?? this.readAccent,
      cardBorder: cardBorder ?? this.cardBorder,
      scrollProgress: scrollProgress ?? this.scrollProgress,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      gold: Color.lerp(gold, other.gold, t)!,
      readerSurface: Color.lerp(readerSurface, other.readerSurface, t)!,
      readerText: Color.lerp(readerText, other.readerText, t)!,
      readSurface: Color.lerp(readSurface, other.readSurface, t)!,
      readAccent: Color.lerp(readAccent, other.readAccent, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      scrollProgress: Color.lerp(scrollProgress, other.scrollProgress, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
