import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:ruqya/core/theme/app_theme.dart';
import 'package:ruqya/data/storage/preferences_store.dart';
import 'package:ruqya/features/display/display_strings.dart';
import 'package:ruqya/features/display/widgets/night_schedule_card.dart';
import 'package:ruqya/features/display/widgets/reader_typography_controls.dart';
import 'package:ruqya/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime at(int hour, [int minute = 0, int day = 7]) => DateTime(2026, 12, day, hour, minute);

String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

const nightly = NightSchedule(enabled: true, start: 19 * 60, end: 5 * 60);

Future<PreferencesStore> freshStore([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return PreferencesStore.open();
}

void main() {
  group('NightSchedule window crossing midnight (19:00 → 05:00)', () {
    for (final (time, expected) in [
      (at(18, 59), false),
      (at(19), true),
      (at(23, 30), true),
      (at(0), true),
      (at(2, 15), true),
      (at(4, 59), true),
      (at(5), false),
      (at(12), false),
    ]) {
      test('${_hhmm(time)} → $expected', () => expect(nightly.isNightAt(time), expected));
    }
  });

  test('same-day window (13:00 → 15:00)', () {
    const nap = NightSchedule(enabled: true, start: 13 * 60, end: 15 * 60);
    expect(nap.isNightAt(at(12, 59)), isFalse);
    expect(nap.isNightAt(at(13)), isTrue);
    expect(nap.isNightAt(at(14, 59)), isTrue);
    expect(nap.isNightAt(at(15)), isFalse);
    expect(nap.isNightAt(at(23)), isFalse);
  });

  test('disabled or empty schedule never forces dark', () {
    expect(nightly.copyWith(enabled: false).isNightAt(at(23)), isFalse);
    expect(const NightSchedule(enabled: true, start: 600, end: 600).isNightAt(at(10)), isFalse);
    expect(nightly.copyWith(enabled: false).nextBoundaryAfter(at(12)), isNull);
  });

  group('nextBoundaryAfter', () {
    test('before the start → today at the start', () => expect(nightly.nextBoundaryAfter(at(12)), at(19)));
    test('in the evening → tomorrow at the end', () => expect(nightly.nextBoundaryAfter(at(21)), at(5, 0, 8)));
    test('after midnight → today at the end', () => expect(nightly.nextBoundaryAfter(at(3)), at(5)));
    test('exactly on a boundary → the next one', () => expect(nightly.nextBoundaryAfter(at(19)), at(5, 0, 8)));
    test('across a month end', () {
      expect(nightly.nextBoundaryAfter(DateTime(2026, 12, 31, 22)), DateTime(2027, 1, 1, 5));
    });
  });

  group('SettingsController', () {
    test('defaults: schedule off 19:00–05:00, Amiri Quran, line height 2.1', () async {
      final settings = SettingsController(await freshStore(), clock: () => at(23));
      expect(settings.nightSchedule, NightSchedule.fallback);
      expect(settings.nightSchedule.start, 19 * 60);
      expect(settings.nightSchedule.end, 5 * 60);
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.quranFont, QuranFont.amiriQuran);
      expect(settings.readerLineHeight, SettingsController.defaultReaderLineHeight);
      settings.dispose();
    });

    test('schedule overrides the chosen appearance only inside the window', () async {
      final store = await freshStore({'settings.appearance': 'reading'});
      var now = at(12);
      final settings = SettingsController(store, clock: () => now)..setNightSchedule(nightly);
      expect(settings.themeMode, ThemeMode.light);
      expect(settings.isNightScheduleActive, isFalse);

      now = at(22);
      var notified = 0;
      settings.addListener(() => notified++);
      settings.reevaluateNightSchedule();
      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.appearance, AppearanceMode.reading, reason: 'the user choice is untouched');
      expect(notified, 1);

      settings.reevaluateNightSchedule();
      expect(notified, 1, reason: 'no change, no rebuild');
      settings.dispose();
    });

    testWidgets('timer flips the theme at the window boundaries', (tester) async {
      final store = await freshStore();
      var now = at(18, 59);
      final settings = SettingsController(store, clock: () => now)..setNightSchedule(nightly);
      expect(settings.themeMode, ThemeMode.system);

      now = at(19);
      await tester.pump(const Duration(minutes: 1));
      expect(settings.themeMode, ThemeMode.dark);

      now = at(5, 0, 8);
      await tester.pump(const Duration(hours: 10));
      expect(settings.themeMode, ThemeMode.system);
      settings.dispose();
    });

    test('schedule, font and line height persist across restarts', () async {
      final store = await freshStore();
      SettingsController(store, clock: () => at(12))
        ..setNightSchedule(const NightSchedule(enabled: true, start: 20 * 60 + 30, end: 6 * 60))
        ..setQuranFont(QuranFont.scheherazade)
        ..setReaderLineHeight(1.8)
        ..dispose();
      await Future<void>.delayed(Duration.zero);

      final restored = SettingsController(store, clock: () => at(21));
      expect(restored.nightSchedule, const NightSchedule(enabled: true, start: 20 * 60 + 30, end: 6 * 60));
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.quranFont, QuranFont.scheherazade);
      expect(restored.readerLineHeight, 1.8);
      restored.dispose();
    });

    test('line height is clamped and reset with the font sizes', () async {
      final settings = SettingsController(await freshStore(), clock: () => at(12));
      settings.setReaderLineHeight(9);
      expect(settings.readerLineHeight, SettingsController.readerLineHeightRange.max);
      settings.resetFontSizes();
      expect(settings.readerLineHeight, SettingsController.defaultReaderLineHeight);
      settings.dispose();
    });

    test('unknown persisted font falls back to the default', () async {
      final settings = SettingsController(await freshStore({'settings.quranFont': 'gone'}), clock: () => at(12));
      expect(settings.quranFont, QuranFont.amiriQuran);
      settings.dispose();
    });
  });

  testWidgets('settings controls render and drive the controller', (tester) async {
    final settings = SettingsController(await freshStore(), clock: () => at(12));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const Scaffold(body: SingleChildScrollView(child: Column(children: [NightScheduleCard(), ReaderTypographyControls()]))),
        ),
      ),
    );

    expect(find.byType(OutlinedButton), findsNothing);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(settings.nightSchedule.enabled, isTrue);
    expect(find.byType(OutlinedButton), findsNWidgets(2));

    await tester.tap(find.text(DisplayStrings.fontScheherazade));
    await tester.pumpAndSettle();
    expect(settings.quranFont, QuranFont.scheherazade);
    final sample = tester.widget<Text>(find.text(DisplayStrings.quranSample));
    expect(sample.style?.fontFamily, QuranFont.scheherazade.family);
    expect(sample.style?.height, SettingsController.defaultReaderLineHeight);
    settings.dispose();
  });
}
