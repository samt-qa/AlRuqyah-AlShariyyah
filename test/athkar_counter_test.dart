import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/models/item_key.dart';
import 'package:ruqya/data/models/volume.dart';
import 'package:ruqya/data/storage/preferences_store.dart';
import 'package:ruqya/features/athkar_counter/repeat_counter_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const key = ItemKey(volumeId: 27, section: 1, block: 2);
  const other = ItemKey(volumeId: 27, section: 1, block: 3);

  Future<PreferencesStore> freshStore() async {
    SharedPreferences.setMockInitialValues({});
    return PreferencesStore.open();
  }

  group('AtharBlock.repeat', () {
    test('defaults to 1 when the JSON has no count', () {
      final block = ContentBlock.fromJson({'type': 'dua', 'text': 'x', 'source': null, 'note': null});
      expect((block as AtharBlock).repeat, 1);
    });

    test('reads the generated count', () {
      final block = ContentBlock.fromJson({'type': 'hadith', 'text': 'x', 'note': 'سبع مرات', 'repeat': 7});
      expect((block as AtharBlock).repeat, 7);
    });

    test('generated volumes carry the counts stated in their notes', () {
      final volume = Volume.fromJson(
        jsonDecode(File('assets/data/volume_13.json').readAsStringSync()) as Map<String, dynamic>,
      );
      final athar = volume.sections.expand((s) => s.blocks).whereType<AtharBlock>().toList();
      int repeatOf(String noteStart) => athar.firstWhere((b) => b.note?.startsWith(noteStart) ?? false).repeat;

      expect(repeatOf('ثلاث مرات'), 3);
      expect(repeatOf('مائة مرة'), 100);
      // A narration that only mentions a number is not a counted dhikr.
      expect(athar.firstWhere((b) => b.text.contains('يفعل ذلك ثلاث مرات')).repeat, 1);
    });
  });

  group('RepeatCounterController', () {
    test('counts up to the target and reports when it is reached', () async {
      final counter = RepeatCounterController(await freshStore());
      expect(counter.advance(key, 3, isRead: false), isFalse);
      expect(counter.advance(key, 3, isRead: false), isFalse);
      expect(counter.count(key), 2);
      expect(counter.advance(key, 3, isRead: false), isTrue);
      expect(counter.count(key), 3);
      expect(counter.count(other), 0);
    });

    test('never exceeds the target (e.g. tapping again after an undo)', () async {
      final counter = RepeatCounterController(await freshStore());
      for (var i = 0; i < 3; i++) {
        counter.advance(key, 3, isRead: false);
      }
      expect(counter.advance(key, 3, isRead: false), isTrue);
      expect(counter.count(key), 3);
    });

    test('tapping a read dhikr un-marks it and restarts the count', () async {
      final counter = RepeatCounterController(await freshStore());
      counter.advance(key, 3, isRead: false);
      expect(counter.advance(key, 3, isRead: true), isTrue);
      expect(counter.count(key), 0);
    });

    test('reset clears one counter and notifies', () async {
      final counter = RepeatCounterController(await freshStore());
      counter.advance(key, 7, isRead: false);
      counter.advance(other, 7, isRead: false);
      var notified = 0;
      counter.addListener(() => notified++);
      counter.reset(key);
      expect(counter.count(key), 0);
      expect(counter.count(other), 1);
      expect(notified, 1);
    });

    test('counts persist within the same day', () async {
      final store = await freshStore();
      DateTime clock() => DateTime(2026, 12, 7, 9);
      RepeatCounterController(store, clock: clock).advance(key, 3, isRead: false);
      expect(RepeatCounterController(store, clock: clock).count(key), 1);
    });

    test('a new day starts every counter from zero', () async {
      final store = await freshStore();
      var now = DateTime(2026, 12, 7, 23, 59);
      final counter = RepeatCounterController(store, clock: () => now);
      counter.advance(key, 3, isRead: false);
      now = DateTime(2026, 12, 8, 0, 1);
      expect(counter.count(key), 0);
      expect(RepeatCounterController(store, clock: () => now).count(key), 0);
    });
  });
}
