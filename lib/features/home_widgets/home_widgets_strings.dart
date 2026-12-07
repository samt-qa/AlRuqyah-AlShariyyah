import '../../core/utils/arabic_numbers.dart';

/// Arabic copy pushed to the Android home-screen widgets.
/// Static labels (widget-picker names, placeholders) live in android/app/src/main/res/values/widget_strings.xml.
abstract final class HomeWidgetsStrings {
  static const ayahOfTheDay = 'آية اليوم';
  static const dhikrOfTheDay = 'ذكر اليوم';

  /// e.g. «قرأت ٣ من ١٢ · ٢٥٪».
  static String progress(int done, int total, int percent) =>
      'قرأت ${done.toArabicDigits} من ${total.toArabicDigits} · ${percent.toArabicDigits}٪';
}
