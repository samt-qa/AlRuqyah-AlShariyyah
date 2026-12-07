import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../../core/utils/reader_text.dart';
import '../../../data/models/volume.dart';

/// A Quran passage as continuous text, like the Mushaf, each ayah closed by its numbered ornament.
class PassageText extends StatelessWidget {
  const PassageText({super.key, required this.block});

  final QuranBlock block;

  @override
  Widget build(BuildContext context) {
    final style = context.quranStyle;
    final numberStyle = style.copyWith(color: context.palette.gold);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final ayah in block.ayat) ...[
            TextSpan(text: ayah.text),
            TextSpan(text: ' ﴿${ayah.number.toArabicDigits}﴾ ', style: numberStyle),
          ],
        ],
      ),
      textAlign: TextAlign.justify,
      textScaler: context.readerTextScaler,
    );
  }
}

/// Hadith / dua body with its source and note.
class AtharContent extends StatelessWidget {
  const AtharContent({super.key, required this.block});

  final AtharBlock block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(block.text, style: context.athkarStyle, textScaler: context.readerTextScaler),
        if (block.note case final note?) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, size: 16, color: context.palette.gold),
              const SizedBox(width: 6),
              Expanded(child: Text(note, style: muted)),
            ],
          ),
        ],
        if (block.source case final source?) ...[
          const SizedBox(height: 8),
          Text('${AppStrings.source}: $source', style: muted?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ],
    );
  }
}

/// Surah name + ayah range chip shown above a group of ayat.
class SurahLabel extends StatelessWidget {
  const SurahLabel({super.key, required this.block});

  final QuranBlock block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Row(
        children: [
          Icon(Icons.auto_stories_rounded, size: 18, color: context.palette.gold),
          const SizedBox(width: 8),
          Text(block.surah, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              block.range,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Plain explanatory paragraph or a highlighted note.
class InfoText extends StatelessWidget {
  const InfoText({super.key, required this.text, this.isNote = false});

  final String text;
  final bool isNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.8));
    if (!isNote) return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: body);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: theme.colorScheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(child: body),
        ],
      ),
    );
  }
}
