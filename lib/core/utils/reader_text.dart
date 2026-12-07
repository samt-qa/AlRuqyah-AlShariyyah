import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../features/settings/settings_controller.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';

/// Typography for Quran / athkar text, driven by the reader font-size setting only
/// (independent from the interface scale, so the two sliders never compound).
extension ReaderText on BuildContext {
  TextScaler get readerTextScaler {
    final settings = watch<SettingsController>();
    final systemFactor = MediaQuery.textScalerOf(this).scale(1) / settings.appScale;
    return TextScaler.linear(systemFactor * settings.readerScale);
  }

  /// Quran text in the user's chosen Mushaf typeface and line spacing.
  TextStyle get quranStyle => TextStyle(
        fontFamily: select<SettingsController, QuranFont>((s) => s.quranFont).family,
        fontSize: 24,
        height: _readerLineHeight,
        color: palette.readerText,
      );

  /// Athkar / hadith text; follows the same line-spacing setting, set slightly tighter.
  TextStyle get athkarStyle => TextStyle(
        fontFamily: AppFonts.naskh,
        fontSize: 20,
        height: _readerLineHeight - SettingsController.athkarLeadingOffset,
        color: palette.readerText,
      );

  double get _readerLineHeight => select<SettingsController, double>((s) => s.readerLineHeight);
}
