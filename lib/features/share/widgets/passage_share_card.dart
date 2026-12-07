import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../share_strings.dart';
import '../shared_passage.dart';

/// The artwork exported by «مشاركة كصورة»: the passage on the reader paper, inside a double gold
/// frame, with its attribution and a small «الرقية الشرعية» footer. Laid out at a fixed logical
/// [width] so every export has the same proportions whatever the device.
class PassageShareCard extends StatelessWidget {
  const PassageShareCard({super.key, required this.passage, this.width = 360});

  final SharedPassage passage;
  final double width;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context);
    final gold = palette.gold;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: width,
        color: theme.scaffoldBackgroundColor,
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: palette.readerSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: gold, width: 1.4),
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: gold.withValues(alpha: 0.45), width: 0.8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Ornament(color: gold),
                const SizedBox(height: 14),
                _PassageBody(passage: passage, textColor: palette.readerText, numberColor: gold),
                if (passage.attribution.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    passage.attribution,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppFonts.ui,
                      fontSize: 12.5,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
                      color: gold,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Divider(height: 1, thickness: 0.6, color: gold.withValues(alpha: 0.4)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.menu_book_rounded, size: 14, color: palette.readAccent),
                    const SizedBox(width: 6),
                    Text(
                      ShareStrings.footer,
                      style: TextStyle(
                        fontFamily: AppFonts.ui,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PassageBody extends StatelessWidget {
  const _PassageBody({required this.passage, required this.textColor, required this.numberColor});

  final SharedPassage passage;
  final Color textColor;
  final Color numberColor;

  @override
  Widget build(BuildContext context) {
    final scale = passage.imageTextScale;
    final style = passage.isQuran
        ? TextStyle(fontFamily: AppFonts.quran, fontSize: 21 * scale, height: 2.0, color: textColor)
        : TextStyle(fontFamily: AppFonts.naskh, fontSize: 18 * scale, height: 1.85, color: textColor);
    final numberStyle = style.copyWith(color: numberColor);

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final segment in passage.segments) ...[
            TextSpan(text: segment.text),
            if (segment.number case final n?) TextSpan(text: ' ﴿${n.toArabicDigits}﴾ ', style: numberStyle),
          ],
        ],
      ),
      textAlign: passage.length <= 160 ? TextAlign.center : TextAlign.justify,
      // The export must not depend on the user's font-size settings.
      textScaler: TextScaler.noScaling,
    );
  }
}

/// Small centred ornament: a gold star between two fading rules.
class _Ornament extends StatelessWidget {
  const _Ornament({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget rule(bool leading) => Expanded(
          child: Container(
            height: 0.8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0), color.withValues(alpha: 0.7)],
                begin: leading ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                end: leading ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
              ),
            ),
          ),
        );

    return Row(
      children: [
        rule(true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('۞', style: TextStyle(fontFamily: AppFonts.quran, fontSize: 18, height: 1.2, color: color)),
        ),
        rule(false),
      ],
    );
  }
}
