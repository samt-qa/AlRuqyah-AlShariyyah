import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_palette.dart';
import '../../core/utils/arabic_numbers.dart';
import '../../data/search/arabic_normalizer.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/future_view.dart';
import '../support/external_link.dart';
import 'faq_repository.dart';
import 'faq_strings.dart';

/// «أسئلة شائعة»: concise, sourced Q&As about ruqya, loaded from `assets/data/faq.json`.
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key, this.repository});

  /// Injectable for tests; defaults to the bundled asset.
  final FaqRepository? repository;

  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const FaqScreen());

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  late final Future<Faq> _faq = (widget.repository ?? FaqRepository()).load();
  String _query = '';

  List<FaqItem> _filter(List<FaqItem> items) {
    final q = normalizeArabic(_query.trim());
    if (q.isEmpty) return items;
    return [
      for (final item in items)
        if (normalizeArabic('${item.question} ${item.answer}').contains(q)) item,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final caption = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.6);

    return Scaffold(
      appBar: AppBar(title: const Text(FaqStrings.title)),
      body: FutureView<Faq>(
        future: _faq,
        builder: (context, faq) {
          final items = _filter(faq.items);
          return ListView(
            padding: ContentWidth.padding(context, top: 8, bottom: 32),
            children: [
              Text(faq.intro, style: theme.textTheme.bodyMedium?.copyWith(height: 1.7)),
              const SizedBox(height: 12),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: FaqStrings.searchHint,
                  prefixIcon: Icon(Icons.search_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(FaqStrings.noResults, textAlign: TextAlign.center, style: caption),
                )
              else
                for (final (i, item) in items.indexed) _FaqCard(number: i + 1, item: item),
              const SizedBox(height: 16),
              Text(FaqStrings.disclaimer, style: caption, textAlign: TextAlign.center),
            ],
          );
        },
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.number, required this.item});

  final int number;
  final FaqItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        key: PageStorageKey<String>(item.question),
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsetsDirectional.fromSTEB(16, 4, 12, 4),
        childrenPadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: CircleAvatar(
          radius: 15,
          backgroundColor: palette.gold.withValues(alpha: 0.15),
          child: Text(
            number.toArabicDigits,
            style: TextStyle(color: palette.gold, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        title: Text(item.question, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.5)),
        children: [
          Text(item.answer, style: theme.textTheme.bodyLarge?.copyWith(height: 1.8)),
          const SizedBox(height: 12),
          Text(
            FaqStrings.sources,
            style: theme.textTheme.labelLarge?.copyWith(color: palette.gold, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          for (final source in item.sources) _SourceRow(source: source),
        ],
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.source});

  final FaqSource source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = source.url;
    final style = theme.textTheme.bodySmall?.copyWith(
      height: 1.6,
      color: url == null ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.primary,
    );
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 2, end: 6),
            child: Icon(url == null ? Icons.menu_book_outlined : Icons.open_in_new_rounded, size: 15, color: style?.color),
          ),
          Expanded(child: Text(source.label, style: style)),
        ],
      ),
    );
    if (url == null) return row;
    return Semantics(
      link: true,
      hint: FaqStrings.openSource,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => openExternalLink(context, Uri.parse(url)),
        child: row,
      ),
    );
  }
}
