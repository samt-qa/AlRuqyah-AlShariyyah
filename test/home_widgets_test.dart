import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/models/volume.dart';
import 'package:ruqya/data/repositories/content_repository.dart';
import 'package:ruqya/features/home_widgets/daily_passage.dart';
import 'package:ruqya/features/home_widgets/home_widgets_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('widget deep links are parsed strictly', () {
    expect(HomeWidgetsService.volumeIdOf(Uri.parse('ruqya://volume/27')), 27);
    expect(HomeWidgetsService.volumeIdOf(Uri.parse('ruqya://volume/')), isNull);
    expect(HomeWidgetsService.volumeIdOf(Uri.parse('ruqya://other/27')), isNull);
    expect(HomeWidgetsService.volumeIdOf(Uri.parse('https://volume/27')), isNull);
    expect(HomeWidgetsService.volumeIdOf(null), isNull);
  });

  test('day number follows the local calendar date, not the hour', () {
    final morning = DailyPassagePicker.dayNumber(DateTime(2026, 3, 29, 0, 5));
    final night = DailyPassagePicker.dayNumber(DateTime(2026, 3, 29, 23, 55));
    expect(morning, night);
    expect(DailyPassagePicker.dayNumber(DateTime(2026, 3, 30, 0, 5)), morning + 1);
  });

  test('consecutive days walk through the volumes', () {
    final ids = [1, 2, 3];
    final day = DateTime(2026, 12, 7);
    final picked = [for (var i = 0; i < 3; i++) DailyPassagePicker.volumeIdFor(day.add(Duration(days: i)), ids)];
    expect(picked.toSet(), ids.toSet());
  });

  group('pick', () {
    const volume = Volume(
      id: 5,
      title: 'مجلد',
      description: '',
      sections: [
        VolumeSection(kind: SectionKind.quran, title: 's', blocks: [
          QuranBlock(surah: 'سورة الإخلاص', range: 'الآية ١', ayat: [Ayah(number: 1, text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ')]),
          TextBlock('شرح لا يظهر في الأداة'),
          AtharBlock(text: 'سُبْحَانَ اللَّهِ', isProphetic: true, source: 'مسلم'),
          AtharBlock(text: 'دعاء بلا مصدر', isProphetic: false),
        ]),
      ],
    );

    test('Quran on even days, athkar on odd days, deterministically', () {
      final even = DateTime(1970, 1, 1); // day 0
      final odd = DateTime(1970, 1, 2); // day 1
      final quran = DailyPassagePicker.pick(volume, even, volumeCount: 1)!;
      expect(quran.isQuran, isTrue);
      expect(quran.text, 'قُلْ هُوَ ٱللَّهُ أَحَدٌ ﴿١﴾');
      expect(quran.reference, 'سورة الإخلاص · الآية ١');
      expect(quran.label, 'آية اليوم');

      final dhikr = DailyPassagePicker.pick(volume, odd, volumeCount: 1)!;
      expect(dhikr.isQuran, isFalse);
      expect(dhikr.label, 'ذكر اليوم');
      expect(DailyPassagePicker.pick(volume, odd, volumeCount: 1)!.text, dhikr.text);
    });

    test('athkar without a source are referenced by the volume title', () {
      final day3 = DateTime(1970, 1, 4); // odd, second athar in the pool
      expect(DailyPassagePicker.pick(volume, day3, volumeCount: 1)!.reference, 'مجلد');
    });

    test('long items are skipped, the shortest is used when nothing is short', () {
      final long = 'ا' * (DailyPassagePicker.maxLength + 1);
      final onlyLong = Volume(id: 1, title: 't', description: '', sections: [
        VolumeSection(kind: SectionKind.dua, title: 's', blocks: [
          AtharBlock(text: '$long$long', isProphetic: false),
          AtharBlock(text: long, isProphetic: false),
        ]),
      ]);
      expect(DailyPassagePicker.pick(onlyLong, DateTime(2026), volumeCount: 1)!.text, long);
    });
  });

  test('every bundled volume yields a short passage for the widget', () async {
    final repository = ContentRepository();
    final catalog = await repository.catalog();
    final ids = [for (final g in catalog.groups) for (final v in g.volumes) v.id];
    for (final id in ids) {
      final passage = DailyPassagePicker.pick(await repository.volume(id), DateTime(2026, 12, 7), volumeCount: ids.length);
      expect(passage, isNotNull, reason: 'volume $id');
      expect(passage!.text.length, lessThanOrEqualTo(DailyPassagePicker.maxLength), reason: 'volume $id');
      expect(passage.toJson().keys, containsAll(['label', 'text', 'reference', 'volume']));
    }
  });
}
