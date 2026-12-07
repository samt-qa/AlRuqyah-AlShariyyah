import 'package:flutter/foundation.dart';

import '../models/catalog.dart';
import '../models/item_key.dart';
import '../models/volume.dart';
import '../repositories/content_repository.dart';
import 'arabic_normalizer.dart';

@immutable
class SearchHit {
  const SearchHit({required this.key, required this.volume, required this.block});

  final ItemKey key;
  final VolumeSummary volume;

  /// A [QuranBlock] or [AtharBlock].
  final ContentBlock block;
}

@immutable
class SearchResults {
  const SearchResults({required this.volumes, required this.hits});

  static const empty = SearchResults(volumes: [], hits: []);

  final List<VolumeSummary> volumes;
  final List<SearchHit> hits;

  bool get isEmpty => volumes.isEmpty && hits.isEmpty;
}

class _Entry {
  _Entry(this.hit, this.text);
  final SearchHit hit;
  final String text;
}

/// In-memory full-text search over every volume. Index is built lazily once.
class ContentSearch {
  ContentSearch(this._repository);

  static ContentSearch? _shared;

  /// Single shared instance bound to [repository].
  static ContentSearch of(ContentRepository repository) {
    final s = _shared;
    if (s != null && identical(s._repository, repository)) return s;
    return _shared = ContentSearch(repository);
  }

  static const minQueryLength = 2;

  final ContentRepository _repository;
  Future<void>? _ready;
  final _entries = <_Entry>[];
  final _volumes = <(VolumeSummary, String)>[];

  Future<void> warmUp() => _ready ??= _build().catchError((Object e) {
        _ready = null;
        throw e;
      });

  Future<void> _build() async {
    final catalog = await _repository.catalog();
    final summaries = [for (final g in catalog.groups) ...g.volumes];
    final groupOf = {for (final g in catalog.groups) for (final v in g.volumes) v.id: g.title};
    final volumes = await Future.wait(summaries.map((s) => _repository.volume(s.id)));
    _entries.clear();
    _volumes.clear();
    for (final (i, summary) in summaries.indexed) {
      _volumes.add((summary, _stems(normalizeArabic('${summary.title} ${summary.description} ${groupOf[summary.id]}'))));
      final volume = volumes[i];
      for (final (si, section) in volume.sections.indexed) {
        for (final (bi, block) in section.blocks.indexed) {
          final text = switch (block) {
            QuranBlock(:final surah, :final ayat) => '$surah ${ayat.map((a) => a.text).join(' ')}',
            AtharBlock(:final text) => text,
            TextBlock() => null,
          };
          if (text == null) continue;
          final key = ItemKey(volumeId: summary.id, section: si, block: bi);
          _entries.add(_Entry(SearchHit(key: key, volume: summary, block: block), normalizeArabic(text)));
        }
      }
    }
  }

  /// Matching volume titles and text blocks; every query word must appear.
  Future<SearchResults> searchAll(String query, {int limit = 100}) async {
    final words = _words(query);
    if (words == null) return SearchResults.empty;
    await warmUp();
    bool matches(String text) => words.every(text.contains);
    return SearchResults(
      volumes: _matchVolumes(query),
      hits: _entries.where((e) => matches(e.text)).take(limit).map((e) => e.hit).toList(growable: false),
    );
  }

  /// Text hits only.
  Future<List<SearchHit>> search(String query, {int limit = 100}) async =>
      (await searchAll(query, limit: limit)).hits;

  /// Volume title hits only.
  Future<List<VolumeSummary>> searchVolumes(String query) async => (await searchAll(query)).volumes;

  /// Topic search over section titles, descriptions and group names.
  /// Tolerant to the article/conjunction prefixes and generic words such as «آيات» or «رقية»,
  /// so «خوف», «آيات الخوف» and «رقية الخوف» all find «آيات الخوف والفزع». Title matches rank first.
  List<VolumeSummary> _matchVolumes(String query) {
    final all = _stems(normalizeArabic(query)).split(' ').where((w) => w.isNotEmpty).toList();
    final words = all.where((w) => !_topicStopWords.contains(w)).toList();
    final terms = words.isEmpty ? all : words;
    if (terms.isEmpty) return const [];
    final hits = [for (final (v, t) in _volumes) if (terms.every(t.contains)) v];
    int rank(VolumeSummary v) => terms.every(_stems(normalizeArabic(v.title)).contains) ? 0 : 1;
    return hits..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  static const _topicStopWords = {'ايات', 'ايه', 'رقيه', 'شرعيه', 'سوره', 'من', 'في', 'عن', 'علي'};
  static const _prefixes = ['وال', 'بال', 'فال', 'كال', 'لل', 'ال'];

  /// Drops leading article/conjunction prefixes from every word.
  static String _stems(String text) => text.split(' ').map((w) {
        for (final p in _prefixes) {
          if (w.startsWith(p) && w.length - p.length >= 2) return w.substring(p.length);
        }
        return w;
      }).join(' ');

  static List<String>? _words(String query) {
    final q = normalizeArabic(query);
    if (q.length < minQueryLength) return null;
    return q.split(' ');
  }
}
