import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/catalog.dart';
import '../../data/models/item_key.dart';
import '../../data/models/volume.dart';
import '../../data/repositories/content_repository.dart';
import '../../data/search/content_search.dart';
import '../../shared/widgets/content_width.dart';
import '../reader/reader_screen.dart';
import '../reader/widgets/content_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final ContentSearch _search = ContentSearch.of(context.read<ContentRepository>());
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  bool _loading = false;
  Object? _error;
  SearchResults _results = SearchResults.empty;
  int _token = 0;

  @override
  void initState() {
    super.initState();
    _search.warmUp().ignore();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => _run(value));
    setState(() {});
  }

  Future<void> _run(String value) async {
    final token = ++_token;
    final query = value.trim();
    if (query.length < ContentSearch.minQueryLength) {
      setState(() {
        _query = query;
        _loading = false;
        _error = null;
        _results = SearchResults.empty;
      });
      return;
    }
    setState(() {
      _query = query;
      _loading = true;
      _error = null;
    });
    try {
      final results = await _search.searchAll(query);
      if (!mounted || token != _token) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || token != _token) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _clear() {
    _controller.clear();
    _debounce?.cancel();
    _run('');
  }

  void _open(VolumeSummary volume, {ItemKey? item}) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ReaderScreen(summary: volume, initialItem: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: (v) {
            _debounce?.cancel();
            _run(v);
          },
          style: theme.textTheme.titleMedium,
          decoration: const InputDecoration(
            hintText: AppStrings.searchHint,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(tooltip: AppStrings.clear, icon: const Icon(Icons.close_rounded), onPressed: _clear),
        ],
      ),
      body: AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    if (_query.length < ContentSearch.minQueryLength) {
      return const _Message(key: ValueKey('hint'), icon: Icons.search_rounded, text: AppStrings.searchStartHint);
    }
    if (_loading && _results.isEmpty) {
      return const Center(key: ValueKey('loading'), child: CircularProgressIndicator());
    }
    if (_error != null) {
      return const _Message(key: ValueKey('error'), icon: Icons.error_outline_rounded, text: AppStrings.loadError);
    }
    if (_results.isEmpty) {
      return const _Message(
          key: ValueKey('empty'), icon: Icons.search_off_rounded, text: AppStrings.searchNoResults);
    }
    final r = _results;
    return ListView(
      key: const ValueKey('results'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: ContentWidth.padding(context, top: 8, bottom: 32),
      children: [
        if (_loading) const LinearProgressIndicator(minHeight: 2),
        if (r.volumes.isNotEmpty) ...[
          _Header(title: AppStrings.searchSections, count: r.volumes.length),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, v) in r.volumes.indexed) ...[
                  if (i > 0) const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.menu_book_rounded, color: context.palette.gold),
                    title: Text(v.title),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: () => _open(v),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (r.hits.isNotEmpty) ...[
          _Header(title: AppStrings.searchTexts, count: r.hits.length),
          for (final hit in r.hits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _HitCard(hit: hit, onTap: () => _open(hit.volume, item: hit.key)),
            ),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        '$title ($count)',
        style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _HitCard extends StatelessWidget {
  const _HitCard({required this.hit, required this.onTap});

  final SearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final block = hit.block;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.bookmark_outline_rounded, size: 16, color: context.palette.gold),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      hit.volume.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...switch (block) {
                QuranBlock() => [SurahLabel(block: block), const SizedBox(height: 8), PassageText(block: block)],
                AtharBlock() => [AtharContent(block: block)],
                TextBlock() => const <Widget>[],
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
