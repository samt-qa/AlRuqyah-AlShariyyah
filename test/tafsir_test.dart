import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/models/volume.dart';
import 'package:ruqya/data/quran/surah_index.dart';
import 'package:ruqya/data/repositories/content_repository.dart';
import 'package:ruqya/features/tafsir/ayah_texts.dart';
import 'package:ruqya/features/tafsir/tafsir_repository.dart';

/// Serves one in-memory JSON file and counts how often it is read.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.files);

  final Map<String, String> files;
  int loads = 0;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    final bytes = utf8.encode(files[key] ?? (throw StateError('missing $key')));
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

QuranBlock _block(String surah, List<int> numbers) => QuranBlock(
      surah: surah,
      range: '',
      ayat: [for (final n in numbers) Ayah(number: n, text: 'ayah $n')],
    );

/// Every Quran passage in the bundled content.
Future<List<QuranBlock>> _allPassages() async {
  final repository = ContentRepository();
  final catalog = await repository.catalog();
  return [
    for (final summary in catalog.groups.expand((g) => g.volumes))
      ...(await repository.volume(summary.id)).sections.expand((s) => s.blocks).whereType<QuranBlock>(),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('surah index', () {
    test('has 114 surahs and resolves names as written in the data', () {
      expect(SurahIndex.names, hasLength(SurahIndex.count));
      expect(SurahIndex.numberOf('سورة الفاتحة'), 1);
      expect(SurahIndex.numberOf('سورة البقرة'), 2);
      expect(SurahIndex.numberOf('الناس'), 114);
      expect(SurahIndex.numberOf('سورة ص'), 38);
      expect(SurahIndex.numberOf('سورة الإسراء'), 17);
      expect(SurahIndex.numberOf('سورة الاسراء'), 17, reason: 'hamza variants are tolerated');
      expect(SurahIndex.numberOf('سورة غير موجودة'), isNull);
      expect(SurahIndex.nameOf(113), 'الفلق');
      expect(SurahIndex.numberOf('سورة الانشراح'), 94);
    });

    test('every surah used in the content is known', () async {
      for (final block in await _allPassages()) {
        expect(SurahIndex.numberOf(block.surah), isNotNull, reason: block.surah);
      }
    });
  });

  group('S:A keying', () {
    test('ayahKey and ayahKeysOf', () {
      expect(ayahKey(2, 255), '2:255');
      expect(ayahKeysOf(_block('سورة البقرة', [255, 256])), ['2:255', '2:256']);
      expect(ayahKeysOf(_block('سورة مجهولة', [1])), isEmpty);
    });

    test('AyahTexts looks up by key and per passage', () {
      const texts = AyahTexts(title: 't', attribution: 'a', ayat: {'113:1': 'one', '113:3': 'three'});
      expect(texts['113:1'], 'one');
      expect(texts.of(113, 3), 'three');
      expect(texts.of(113, 2), isNull);
      expect(texts.forPassage(_block('سورة الفلق', [1, 2, 3])), ['one', null, 'three']);
      expect(texts.forPassage(_block('سورة مجهولة', [1, 2])), [null, null]);
    });

    test('shared explanations resolve through refs and group consecutive ayat', () {
      final texts = AyahTexts.fromJson({
        'title': 't',
        'attribution': 'a',
        'ayat': {'91:1': 'oath', '91:11': 'thamud'},
        'refs': {'91:2': '91:1', '91:3': '91:1'},
      });
      expect(texts['91:3'], 'oath');
      expect(texts.anchorOf('91:2'), '91:1');
      final groups = texts.groupsOf(_block('سورة الشمس', [1, 2, 3, 11]));
      expect(groups.map((g) => (g.start, g.ayat.length, g.text)), [(0, 3, 'oath'), (3, 1, 'thamud')]);
    });
  });

  group('TafsirRepository', () {
    test('loads lazily and caches each file', () async {
      final bundle = _FakeBundle({
        TafsirSource.muyassar.assetPath: jsonEncode({
          'id': 'muyassar',
          'title': 'التفسير الميسر',
          'attribution': 'src',
          'ayat': {'1:1': 'basmala'},
        }),
      });
      final repository = TafsirRepository(bundle: bundle);
      expect(bundle.loads, 0);

      final first = await repository.load(TafsirSource.muyassar);
      final second = await repository.load(TafsirSource.muyassar);
      expect(identical(first, second), isTrue);
      expect(bundle.loads, 1);
      expect(first.of(1, 1), 'basmala');
      expect(first.title, 'التفسير الميسر');
    });

    test('bundled files cover every ayah in the content', () async {
      final tafsir = TafsirRepository();
      // Sa'di comments on groups of ayat, so only the per-ayah sources must be complete.
      final sources = <AyahTextSource>[
        TafsirSource.muyassar,
        ...MeaningsLanguage.values.where((l) => l.isEnabled),
      ];
      final loaded = {for (final s in sources) s: await tafsir.load(s)};

      for (final block in await _allPassages()) {
        for (final key in ayahKeysOf(block)) {
          for (final MapEntry(key: source, value: texts) in loaded.entries) {
            expect(texts[key], isNotNull, reason: '${source.id} $key');
          }
        }
      }
    });
  });
}
