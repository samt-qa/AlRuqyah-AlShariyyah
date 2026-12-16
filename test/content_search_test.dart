import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/models/volume.dart';
import 'package:ruqya/data/repositories/content_repository.dart';
import 'package:ruqya/data/search/arabic_normalizer.dart';
import 'package:ruqya/data/search/content_search.dart';
import 'package:ruqya/features/faq/faq_repository.dart';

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

  group('hand-authored volumes (31–33) are indexed', () {
    for (final (query, title) in [
      ('عيادة المريض', 'عيادة المريض وآداب المرض'),
      ('الغضب', 'الاستعاذة عند الغضب والفزع ودخول الخلاء'),
      ('الحبة السوداء', 'الاستشفاء بالعسل وزمزم والحبة السوداء والزيت'),
    ]) {
      test(query, () async {
        final results = await search.searchAll(query);
        expect(results.volumes.map((v) => v.title), contains(title));
      });
    }
  });

  group('Quranic-theme volumes (34–41) are indexed', () {
    for (final (query, title) in [
      ('الملائكة', 'آيات الملائكة'),
      ('أهل الكتاب', 'آيات أهل الكتاب'),
      ('العلم والحكمة', 'آيات العلم والحكمة'),
      ('بر الوالدين', 'آيات الأسرة والأرحام'),
    ]) {
      test(query, () async {
        final results = await search.searchAll(query);
        expect(results.volumes.map((v) => v.title), contains(title));
      });
    }
  });

  test('imported volumes credit their source and carry only Quran and guidance', () async {
    final repository = ContentRepository();
    final catalog = await repository.catalog();
    final topics = catalog.groups.singleWhere((g) => g.id == 'topics');
    expect(topics.volumes.map((v) => v.id).toSet(), {34, 35, 36, 37, 38, 39, 40, 41});
    for (final summary in topics.volumes) {
      final volume = await repository.volume(summary.id);
      expect(volume.intro, contains('خالد الحبشي'), reason: volume.title);
      expect(volume.sections.map((s) => s.kind).toSet(), {SectionKind.quran, SectionKind.guidance});
      expect(summary.ayatCount, greaterThan(100), reason: volume.title);
    }
  });

  test('FAQ asset parses with sourced answers', () async {
    final faq = await FaqRepository().load();
    expect(faq.items.length, inInclusiveRange(12, 20));
    for (final item in faq.items) {
      expect(item.question, isNotEmpty);
      expect(item.answer, isNotEmpty);
      expect(item.sources, isNotEmpty, reason: item.question);
      for (final source in item.sources) {
        if (source.url != null) expect(Uri.parse(source.url!).isScheme('https'), isTrue);
      }
    }
  });

  test('text search finds Ayat al-Kursi without tashkeel and points at a real item', () async {
    final hits = await search.search('الله لا اله الا هو الحي القيوم');
    expect(hits, isNotEmpty);
    expect(hits.first.key.volumeId, greaterThan(0));
  });
}
