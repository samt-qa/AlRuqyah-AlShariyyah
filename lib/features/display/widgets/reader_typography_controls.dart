import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/arabic_numbers.dart';
import '../../../core/utils/reader_text.dart';
import '../../settings/settings_controller.dart';
import '../display_strings.dart';

/// Quran typeface picker + reader line-spacing slider, with a live Quran sample.
/// Lives in the font-size card of the «المظهر والخط» settings page.
class ReaderTypographyControls extends StatelessWidget {
  const ReaderTypographyControls({super.key});

  static const fontLabels = {
    QuranFont.amiriQuran: DisplayStrings.fontAmiriQuran,
    QuranFont.scheherazade: DisplayStrings.fontScheherazade,
  };

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final textTheme = Theme.of(context).textTheme;
    final range = SettingsController.readerLineHeightRange;
    final lineHeight = settings.readerLineHeight;
    final lineHeightLabel = _formatDecimal(lineHeight);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(DisplayStrings.quranTypeface, style: textTheme.bodyLarge),
        const SizedBox(height: 8),
        SegmentedButton<QuranFont>(
          showSelectedIcon: false,
          segments: [
            for (final font in QuranFont.values)
              ButtonSegment(
                value: font,
                label: Text(fontLabels[font]!, style: TextStyle(fontFamily: font.family, fontSize: 17)),
              ),
          ],
          selected: {settings.quranFont},
          onSelectionChanged: (s) => settings.setQuranFont(s.single),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: Text(DisplayStrings.lineSpacing, style: textTheme.bodyLarge)),
            Text(lineHeightLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.density_small_rounded, size: 18),
            Expanded(
              child: Slider(
                value: lineHeight,
                min: range.min,
                max: range.max,
                divisions: ((range.max - range.min) / 0.1).round(),
                label: lineHeightLabel,
                onChanged: settings.setReaderLineHeight,
              ),
            ),
            const Icon(Icons.format_line_spacing_rounded, size: 22),
          ],
        ),
        Text(
          DisplayStrings.quranSample,
          style: context.quranStyle,
          textScaler: context.readerTextScaler,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// 2.1 → "٢٫١" (Arabic decimal separator).
  static String _formatDecimal(double value) {
    final tenths = (value * 10).round();
    return '${(tenths ~/ 10).toArabicDigits}٫${(tenths % 10).toArabicDigits}';
  }
}
