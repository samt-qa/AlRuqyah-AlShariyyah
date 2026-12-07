import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/storage/preferences_store.dart';

enum AppearanceMode { system, light, dark, reading }

enum HomeLayout { list, grid }

/// User preferences: appearance, font scales and haptics. Persisted on every change.
class SettingsController extends ChangeNotifier {
  SettingsController(this._store) {
    _appearance = AppearanceMode.values.asNameMap()[_store.getString(_kAppearance)] ?? AppearanceMode.system;
    _readerScale = _store.getDouble(_kReaderScale) ?? defaultScale;
    _appScale = _store.getDouble(_kAppScale) ?? defaultScale;
    _haptics = _store.getBool(_kHaptics) ?? true;
    _homeLayout = HomeLayout.values.asNameMap()[_store.getString(_kHomeLayout)] ?? HomeLayout.grid;
  }

  static const _kAppearance = 'settings.appearance';
  static const _kReaderScale = 'settings.readerScale';
  static const _kAppScale = 'settings.appScale';
  static const _kHaptics = 'settings.haptics';
  static const _kHomeLayout = 'settings.homeLayout';

  static const defaultScale = 1.0;
  static const readerScaleRange = (min: 0.8, max: 2.0);
  static const appScaleRange = (min: 0.85, max: 1.4);

  final PreferencesStore _store;

  late AppearanceMode _appearance;
  late double _readerScale;
  late double _appScale;
  late bool _haptics;
  late HomeLayout _homeLayout;

  AppearanceMode get appearance => _appearance;

  /// Extra scale for Quran / athkar text only.
  double get readerScale => _readerScale;

  /// Scale for the whole interface (titles, lists, buttons…).
  double get appScale => _appScale;

  bool get haptics => _haptics;

  HomeLayout get homeLayout => _homeLayout;

  ThemeMode get themeMode => switch (_appearance) {
        AppearanceMode.system => ThemeMode.system,
        AppearanceMode.dark => ThemeMode.dark,
        AppearanceMode.light || AppearanceMode.reading => ThemeMode.light,
      };

  /// Reading mode replaces the light theme with the warm paper theme.
  ThemeData get lightTheme => _appearance == AppearanceMode.reading ? AppTheme.reading() : AppTheme.light();

  void setAppearance(AppearanceMode value) =>
      _update(() => _appearance = value, () => _store.setString(_kAppearance, value.name));

  void setReaderScale(double value) {
    final v = value.clamp(readerScaleRange.min, readerScaleRange.max).toDouble();
    _update(() => _readerScale = v, () => _store.setDouble(_kReaderScale, v));
  }

  void setAppScale(double value) {
    final v = value.clamp(appScaleRange.min, appScaleRange.max).toDouble();
    _update(() => _appScale = v, () => _store.setDouble(_kAppScale, v));
  }

  void setHaptics(bool value) => _update(() => _haptics = value, () => _store.setBool(_kHaptics, value));

  void toggleHomeLayout() {
    final next = _homeLayout == HomeLayout.grid ? HomeLayout.list : HomeLayout.grid;
    _update(() => _homeLayout = next, () => _store.setString(_kHomeLayout, next.name));
  }

  void resetFontSizes() {
    setReaderScale(defaultScale);
    setAppScale(defaultScale);
  }

  void _update(VoidCallback apply, Future<void> Function() persist) {
    apply();
    notifyListeners();
    persist();
  }
}
