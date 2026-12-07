import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/repositories/content_repository.dart';
import 'package:ruqya/data/search/arabic_normalizer.dart';
import 'package:ruqya/data/search/content_search.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final search = ContentSearch(ContentRepository());

  test('normalizer ignores tashkeel and alef forms', () {
    expect(normalizeArabic('ٱلْحَمْدُ لِلَّهِ'), normalizeArabic('الحمد لله'));
    expect(normalizeArabic('آيَات'), 'ايات');
  });

  group('topic search finds the right section first', () {
    for (final query in ['خوف', 'الخوف', 'آيات الخوف', 'رقية الخوف']) {
      test(query, () async {
        final results = await search.searchAll(query);
        expect(results.volumes, isNotEmpty);
        expect(results.volumes.first.title, 'آيات الخوف والفزع');
      });
    }

    test('العين', () async {
      final results = await search.searchAll('العين');
      expect(results.volumes.first.title, 'آيات العين والحسد');
    });

    test('السحر', () async {
      final results = await search.searchAll('السحر');
      expect(results.volumes.map((v) => v.title), contains('آيات السحر وإبطاله'));
    });
  });

  test('text search finds Ayat al-Kursi without tashkeel and points at a real item', () async {
    final hits = await search.search('الله لا اله الا هو الحي القيوم');
    expect(hits, isNotEmpty);
    expect(hits.first.key.volumeId, greaterThan(0));
  });
}
