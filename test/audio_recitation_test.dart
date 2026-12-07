import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/models/item_key.dart';
import 'package:ruqya/data/models/volume.dart';
import 'package:ruqya/features/audio/data/playlist_layout.dart';
import 'package:ruqya/features/audio/data/recitation_source.dart';
import 'package:ruqya/features/audio/data/reciter.dart';
import 'package:ruqya/data/quran/surah_index.dart';

List<Volume> _bundledVolumes() {
  final files = Directory('assets/data').listSync().whereType<File>().where((f) => f.path.contains('volume_')).toList();
  return [for (final f in files) Volume.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)];
}

void main() {
  group('SurahIndex', () {
    test('lists 114 distinct surahs', () {
      expect(SurahIndex.names, hasLength(114));
      expect(SurahIndex.names.toSet(), hasLength(114));
    });

    test('maps every name, with and without the «سورة» prefix, to its number', () {
      for (final (i, name) in SurahIndex.names.indexed) {
        expect(SurahIndex.numberOf(name), i + 1, reason: name);
        expect(SurahIndex.numberOf('سورة $name'), i + 1, reason: name);
      }
    });

    test('tolerates spelling variants and aliases', () {
      expect(SurahIndex.numberOf('سورة الاخلاص'), 112);
      expect(SurahIndex.numberOf('سُورَةُ الفَاتِحَة'), 1);
      expect(SurahIndex.numberOf('سورة الانشراح'), 94);
      expect(SurahIndex.numberOf(' سورة  آل عمران '), 3);
      expect(SurahIndex.numberOf('سورة غير موجودة'), isNull);
    });

    test('maps every surah used in the bundled volumes, with valid ayah numbers', () {
      final volumes = _bundledVolumes();
      expect(volumes, isNotEmpty);
      for (final volume in volumes) {
        final blocks = volume.sections.expand((s) => s.blocks).whereType<QuranBlock>().toList();
        for (final block in blocks) {
          expect(SurahIndex.numberOf(block.surah), isNotNull, reason: '${block.surah} (volume ${volume.id})');
          expect(block.ayat.every((a) => a.number > 0 && a.number <= 286), isTrue, reason: block.surah);
        }
        expect(passagesOf(volume), hasLength(blocks.length), reason: 'volume ${volume.id}');
      }
    });
  });

  group('AyahRef', () {
    test('builds everyayah file names and URLs', () {
      const ref = AyahRef(2, 255);
      expect(ref.fileName, '002255.mp3');
      expect(const AyahRef(114, 6).fileName, '114006.mp3');
      expect(
        ref.remoteUri(const Reciter(folder: 'Alafasy_128kbps', name: '')).toString(),
        'https://everyayah.com/data/Alafasy_128kbps/002255.mp3',
      );
    });

    test('passage ayat follow the block', () {
      const block = QuranBlock(
        surah: 'سورة البقرة',
        range: 'الآيات ١–٢',
        ayat: [Ayah(number: 1, text: 'الم'), Ayah(number: 2, text: '…')],
      );
      final passage = RecitationPassage.of(const ItemKey(volumeId: 1, section: 0, block: 0), block)!;
      expect(passage.ayat, const [AyahRef(2, 1), AyahRef(2, 2)]);
    });
  });

  group('AudioStorage', () {
    late Directory temp;
    late AudioStorage storage;
    final reciter = Reciter.all.first;
    const ref = AyahRef(1, 1);

    setUp(() {
      temp = Directory.systemTemp.createTempSync('ruqya_audio');
      storage = AudioStorage(baseDirectory: () async => temp);
    });

    tearDown(() => temp.deleteSync(recursive: true));

    test('lays files out per reciter', () async {
      final file = await storage.fileFor(reciter, ref);
      expect(file.uri.pathSegments.reversed.take(3).toList().reversed, ['recitations', reciter.folder, '001001.mp3']);
    });

    test('streams until the ayah is downloaded, then plays the local file', () async {
      expect(await storage.uriFor(reciter, ref), ref.remoteUri(reciter));
      final file = await storage.fileFor(reciter, ref);
      await file.create(recursive: true);
      expect(await storage.uriFor(reciter, ref), file.uri);
    });
  });

  group('Reciter', () {
    test('folders are unique and unknown ids fall back', () {
      expect(Reciter.all.map((r) => r.folder).toSet(), hasLength(Reciter.all.length));
      expect(Reciter.byFolder('Husary_128kbps').name, isNotEmpty);
      expect(Reciter.byFolder('missing'), Reciter.fallback);
      expect(Reciter.byFolder(null), Reciter.fallback);
    });
  });

  group('PlaylistLayout', () {
    test('repeats each passage back to back', () {
      final layout = PlaylistLayout([2, 3], repeat: 3);
      expect(layout.starts, [0, 6]);
      expect(layout.length, 15);
      expect(layout.passageAt(0), 0);
      expect(layout.passageAt(5), 0);
      expect(layout.passageAt(6), 1);
      expect(layout.passageAt(14), 1);
    });

    test('lays an endless repeat out once', () {
      final layout = PlaylistLayout([4, 1, 2], repeat: repeatForever);
      expect(layout.copies, 1);
      expect(layout.starts, [0, 4, 5]);
      expect(layout.length, 7);
      expect([for (var i = 0; i < 7; i++) layout.passageAt(i)], [0, 0, 0, 0, 1, 2, 2]);
    });
  });
}
