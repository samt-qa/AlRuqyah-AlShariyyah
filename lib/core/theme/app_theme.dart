import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/content_width.dart';
import 'app_palette.dart';

abstract final class AppFonts {
  static const ui = 'Tajawal';
  static const quran = 'AmiriQuran';
  static const naskh = 'Amiri';
}

/// Builds the three visual modes from a single recipe, so they never drift apart.
abstract final class AppTheme {
  static const _seed = Color(0xFF1E6B57);

  static ThemeData light() => _build(
        scheme: ColorScheme.fromSeed(seedColor: _seed),
        palette: AppPalette.light,
        scaffold: const Color(0xFFF6F7F4),
      );

  static ThemeData dark() => _build(
        scheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
        palette: AppPalette.dark,
        scaffold: const Color(0xFF0F1513),
      );

  static ThemeData reading() => _build(
        scheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7A6A2E),
          surface: const Color(0xFFF4EBD6),
        ),
        palette: AppPalette.reading,
        scaffold: const Color(0xFFF4EBD6),
      );

  static ThemeData _build({
    required ColorScheme scheme,
    required AppPalette palette,
    required Color scaffold,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.ui,
      scaffoldBackgroundColor: scaffold,
      extensions: [palette],
    );
    final radius = BorderRadius.circular(20);

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontFamily: AppFonts.ui,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.readerSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
      dividerTheme: DividerThemeData(color: palette.cardBorder, space: 1),
      // Sheets stay a comfortable width on tablets.
      bottomSheetTheme: const BottomSheetThemeData(constraints: BoxConstraints(maxWidth: ContentWidth.sheet)),
    );
  }
}
