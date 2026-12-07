import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_palette.dart';
import '../../core/utils/reader_text.dart';
import '../../data/models/volume.dart';
import '../../shared/widgets/section_header.dart';
import 'ayah_texts.dart';
import 'meanings_controller.dart';
import 'tafsir_repository.dart';
import 'tafsir_strings.dart';

/// Subtle translation paragraph, laid out in the language's own direction.
class MeaningText extends StatelessWidget {
  const MeaningText({super.key, required this.text, required this.language});

  final String text;
  final MeaningsLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: language.direction,
      child: Text(
        text,
        textAlign: TextAlign.start,
        textScaler: context.readerTextScaler,
        style: theme.textTheme.bodyMedium?.copyWith(
          height: 1.6,
          color: theme.colorScheme.onSurfaceVariant,
          fontStyle: language.direction == TextDirection.ltr ? FontStyle.italic : null,
        ),
      ),
    );
  }
}

/// Shows [child] (a Quran passage) followed by its translation of meanings, when one is selected.
class WithMeanings extends StatelessWidget {
  const WithMeanings({super.key, required this.block, required this.child});

  final QuranBlock block;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final language = context.select<MeaningsController, MeaningsLanguage>((m) => m.language);
    if (!language.isEnabled) return child;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        FutureBuilder<AyahTexts>(
          future: context.read<TafsirRepository>().load(language),
          builder: (context, snapshot) {
            final texts = snapshot.data;
            if (texts == null) return const SizedBox.shrink();
            final ayat = texts.forPassage(block);
            final parts = [
              for (final (i, text) in ayat.indexed)
                if (text != null) '$text (${block.ayat[i].number})',
            ];
            return Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsetsDirectional.only(top: 10),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: context.palette.cardBorder)),
              ),
              child: MeaningText(
                text: parts.isEmpty ? TafsirStrings.translationUnavailable : parts.join(' '),
                language: parts.isEmpty ? MeaningsLanguage.none : language,
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Settings section to pick the translation of meanings.
class MeaningsSettingsSection extends StatelessWidget {
  const MeaningsSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final meanings = context.watch<MeaningsController>();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: TafsirStrings.meanings, icon: Icons.translate_rounded),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final language in MeaningsLanguage.values)
                      ChoiceChip(
                        label: Text(language.label),
                        selected: meanings.language == language,
                        onSelected: (_) => meanings.setLanguage(language),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  TafsirStrings.meaningsHint,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
