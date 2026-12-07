import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruqya/core/theme/app_palette.dart';
import 'package:ruqya/features/settings/settings_controller.dart';

import '../helpers/memory_store.dart';

void main() {
  DateTime noon() => DateTime(2026, 1, 1, 12);

  test('defaults', () async {
    final settings = SettingsController(await memoryStore(), clock: noon);
    expect(settings.appearance, AppearanceMode.system);
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.readerScale, SettingsController.defaultScale);
    expect(settings.appScale, SettingsController.defaultScale);
    expect(settings.haptics, isTrue);
    expect(settings.homeLayout, HomeLayout.grid);
  });

  test('appearance maps to theme mode; reading mode swaps the light theme', () async {
    final settings = SettingsController(await memoryStore(), clock: noon);
    final expected = {
      AppearanceMode.system: ThemeMode.system,
      AppearanceMode.light: ThemeMode.light,
      AppearanceMode.dark: ThemeMode.dark,
      AppearanceMode.reading: ThemeMode.light,
    };
    for (final MapEntry(key: mode, value: themeMode) in expected.entries) {
      settings.setAppearance(mode);
      expect(settings.themeMode, themeMode, reason: mode.name);
    }
    expect(settings.lightTheme.extension<AppPalette>(), AppPalette.reading);
    settings.setAppearance(AppearanceMode.light);
    expect(settings.lightTheme.extension<AppPalette>(), AppPalette.light);
  });

  test('scales are clamped to their ranges and reset together', () async {
    final settings = SettingsController(await memoryStore(), clock: noon)
      ..setReaderScale(9)
      ..setAppScale(0.1);
    expect(settings.readerScale, SettingsController.readerScaleRange.max);
    expect(settings.appScale, SettingsController.appScaleRange.min);

    settings.resetFontSizes();
    expect(settings.readerScale, SettingsController.defaultScale);
    expect(settings.appScale, SettingsController.defaultScale);
  });

  test('changes notify listeners and persist across restarts', () async {
    final store = await memoryStore();
    final settings = SettingsController(store, clock: noon);
    var notified = 0;
    settings
      ..addListener(() => notified++)
      ..setAppearance(AppearanceMode.dark)
      ..setReaderScale(1.5)
      ..setHaptics(false)
      ..toggleHomeLayout();
    expect(notified, 4);

    final restarted = SettingsController(store, clock: noon);
    expect(restarted.appearance, AppearanceMode.dark);
    expect(restarted.readerScale, 1.5);
    expect(restarted.haptics, isFalse);
    expect(restarted.homeLayout, HomeLayout.list);
  });

  test('unknown stored values fall back to defaults', () async {
    final settings = SettingsController(
      await memoryStore({'settings.appearance': 'neon', 'settings.homeLayout': 'carousel'}),
      clock: noon,
    );
    expect(settings.appearance, AppearanceMode.system);
    expect(settings.homeLayout, HomeLayout.grid);
  });
}
