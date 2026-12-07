import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/data/models/volume.dart';
import 'package:ruqya/data/storage/preferences_store.dart';
import 'package:ruqya/features/focus_mode/auto_scroll_settings.dart';
import 'package:ruqya/features/focus_mode/focus_mode_controller.dart';
import 'package:ruqya/features/share/shared_passage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeEffects extends FocusSystemEffects {
  int entered = 0;
  int exited = 0;

  @override
  Future<void> enter() async => entered++;

  @override
  Future<void> exit() async => exited++;
}

void main() {
  group('SharedPassage', () {
    final quran = QuranBlock(
      surah: 'سورة البقرة',
      range: 'الآيات ١–٣',
      ayat: [for (var n = 1; n <= 3; n++) Ayah(number: n, text: 'آية' * 100)],
    );

    test('plain text keeps ayah markers and the attribution', () {
      final text = SharedPassage.quran(quran).plainText;
      expect(text, contains('﴿١﴾'));
      expect(text, endsWith('[سورة البقرة • الآيات ١–٣]'));
    });

    test('a dhikr without source shares only its text', () {
      const block = AtharBlock(text: 'سبحان الله', isProphetic: false);
      expect(SharedPassage.athar(block).plainText, 'سبحان الله');
    });

    test('short passages are left untouched for the image', () {
      final passage = SharedPassage.quran(quran);
      expect(identical(passage.fittedForImage(maxChars: 10000), passage), isTrue);
    });

    test('long Quran passages keep whole ayat and relabel the range', () {
      final fitted = SharedPassage.quran(quran).fittedForImage(maxChars: 700);
      expect(fitted.truncated, isTrue);
      expect(fitted.segments.length, 2);
      expect(fitted.attribution, 'سورة البقرة • الآيات ١–٢');
    });

    test('long athkar are cut at a word boundary with an ellipsis', () {
      final block = AtharBlock(text: List.filled(400, 'كلمة').join(' '), isProphetic: true, source: 'مسلم');
      final fitted = SharedPassage.athar(block).fittedForImage(maxChars: 100);
      expect(fitted.length, lessThanOrEqualTo(102));
      expect(fitted.segments.single.text, endsWith('كلمة …'));
      expect(fitted.attribution, 'مسلم');
    });

    test('text scale shrinks as the passage grows', () {
      SharedPassage of(int n) => SharedPassage.athar(AtharBlock(text: 'ا' * n, isProphetic: false));
      expect(of(100).imageTextScale, greaterThan(of(500).imageTextScale));
      expect(of(500).imageTextScale, greaterThan(of(1000).imageTextScale));
    });
  });

  group('AutoScrollSettings', () {
    test('steps within bounds and persists the level', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await PreferencesStore.open();
      final settings = AutoScrollSettings(store);
      expect(settings.level, AutoScrollSettings.defaultLevel);

      for (var i = 0; i < 20; i++) {
        settings.faster();
      }
      expect(settings.canSpeedUp, isFalse);
      expect(settings.pixelsPerSecond, AutoScrollSettings.speeds.last);

      settings.slower();
      expect(AutoScrollSettings(store).level, AutoScrollSettings.speeds.length - 2);
    });
  });

  group('FocusModeController', () {
    test('enters and exits once, and stops auto-scroll on exit', () {
      final effects = _FakeEffects();
      final focus = FocusModeController(effects: effects);

      focus.togglePlaying(); // Ignored while the mode is off.
      expect(focus.playing, isFalse);

      focus
        ..enter()
        ..enter()
        ..togglePlaying();
      expect((focus.active, focus.playing, effects.entered), (true, true, 1));

      focus
        ..exit()
        ..exit();
      expect((focus.active, focus.playing, effects.exited), (false, false, 1));
    });

    test('dispose releases the system effects when still active', () {
      final effects = _FakeEffects();
      FocusModeController(effects: effects)
        ..enter()
        ..dispose();
      expect(effects.exited, 1);
    });
  });
}
