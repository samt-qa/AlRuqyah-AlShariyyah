import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_palette.dart';
import '../../core/utils/reader_text.dart';
import '../../data/models/volume.dart';
import '../../shared/widgets/future_view.dart';
import '../reader/widgets/content_widgets.dart';
import 'ayah_texts.dart';
import 'meanings_controller.dart';
import 'meanings_widgets.dart';
import 'tafsir_repository.dart';
import 'tafsir_strings.dart';

/// Item-menu entry that closes the menu and opens the tafsir of [passage].
class TafsirMenuTile extends StatelessWidget {
  const TafsirMenuTile({super.key, required this.passage});

  final QuranBlock passage;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.menu_book_rounded),
      title: const Text(TafsirStrings.tafsir),
      subtitle: const Text(TafsirStrings.tafsirHint),
      onTap: () {
        final navigator = Navigator.of(context);
        navigator.pop();
        showTafsirSheet(navigator.context, passage);
      },
    );
  }
}

/// Draggable sheet listing each ayah of [passage] with its tafsir (and translation, if enabled).
Future<void> showTafsirSheet(BuildContext context, QuranBlock passage) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) => _TafsirSheet(passage: passage, scroll: scroll),
    ),
  );
}

class _TafsirSheet extends StatefulWidget {
  const _TafsirSheet({required this.passage, required this.scroll});

  final QuranBlock passage;
  final ScrollController scroll;

  @override
  State<_TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends State<_TafsirSheet> {
  TafsirSource _source = TafsirSource.muyassar;
  (TafsirSource, MeaningsLanguage)? _loadedFor;
  late Future<List<AyahTexts>> _texts;

  /// Loads the selected tafsir (+ translation), reusing the future while the choice is unchanged.
  Future<List<AyahTexts>> _textsFor(MeaningsLanguage language) {
    final choice = (_source, language);
    if (choice != _loadedFor) {
      _loadedFor = choice;
      final repository = context.read<TafsirRepository>();
      _texts = Future.wait([
        repository.load(_source),
        if (language.isEnabled) repository.load(language),
      ]);
    }
    return _texts;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passage = widget.passage;
    final language = context.select<MeaningsController, MeaningsLanguage>((m) => m.language);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(
            children: [
              Icon(Icons.auto_stories_rounded, color: context.palette.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${passage.surah} · ${passage.range}',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedButton<TafsirSource>(
            segments: [
              for (final source in TafsirSource.values) ButtonSegment(value: source, label: Text(source.label)),
            ],
            selected: {_source},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => setState(() => _source = selection.first),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: FutureView<List<AyahTexts>>(
            future: _textsFor(language),
            builder: (context, loaded) => _AyatList(
              passage: passage,
              tafsir: loaded.first,
              meanings: loaded.length > 1 ? loaded[1] : null,
              language: language,
              scroll: widget.scroll,
            ),
          ),
        ),
      ],
    );
  }
}

class _AyatList extends StatelessWidget {
  const _AyatList({
    required this.passage,
    required this.tafsir,
    required this.meanings,
    required this.language,
    required this.scroll,
  });

  final QuranBlock passage;
  final AyahTexts tafsir;
  final AyahTexts? meanings;
  final MeaningsLanguage language;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = tafsir.groupsOf(passage);
    final meaningTexts = meanings?.forPassage(passage);
    final tafsirStyle = context.athkarStyle.copyWith(fontSize: 18);
    final caption = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return ListView.separated(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      itemCount: groups.length + 1,
      separatorBuilder: (_, _) => const Divider(height: 32),
      itemBuilder: (context, i) {
        if (i == groups.length) {
          return Text([tafsir.attribution, ?meanings?.attribution].join('\n'), style: caption);
        }
        final group = groups[i];
        final translations = [
          for (final (j, ayah) in group.ayat.indexed)
            if (meaningTexts?[group.start + j] case final text?) '$text (${ayah.number})',
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PassageText(block: QuranBlock(surah: passage.surah, range: passage.range, ayat: group.ayat)),
            const SizedBox(height: 8),
            Text(
              group.text ?? TafsirStrings.unavailable,
              style: tafsirStyle,
              textAlign: TextAlign.justify,
              textScaler: context.readerTextScaler,
            ),
            if (translations.isNotEmpty) ...[
              const SizedBox(height: 10),
              MeaningText(text: translations.join(' '), language: language),
            ],
          ],
        );
      },
    );
  }
}
