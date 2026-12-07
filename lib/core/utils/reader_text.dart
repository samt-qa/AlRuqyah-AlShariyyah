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

  TextStyle get quranStyle => TextStyle(
        fontFamily: AppFonts.quran,
        fontSize: 24,
        height: 2.1,
        color: palette.readerText,
      );

  TextStyle get athkarStyle => TextStyle(
        fontFamily: AppFonts.naskh,
        fontSize: 20,
        height: 1.9,
        color: palette.readerText,
      );
}
