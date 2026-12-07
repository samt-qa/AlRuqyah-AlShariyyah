import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/storage/preferences_store.dart';
import '../display/night_schedule.dart';
import '../display/quran_font.dart';

export '../display/night_schedule.dart';
export '../display/quran_font.dart';

enum AppearanceMode { system, light, dark, reading }

enum HomeLayout { list, grid }

/// User preferences: appearance, font scales and haptics. Persisted on every change.
class SettingsController extends ChangeNotifier {
  /// [clock] is injectable so the night schedule can be tested deterministically.
  SettingsController(this._store, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _appearance = AppearanceMode.values.asNameMap()[_store.getString(_kAppearance)] ?? AppearanceMode.system;
    _quranFont = QuranFont.values.asNameMap()[_store.getString(_kQuranFont)] ?? QuranFont.amiriQuran;
    _readerLineHeight = _store.getDouble(_kReaderLineHeight) ?? defaultReaderLineHeight;
    _nightSchedule = NightSchedule(
      enabled: _store.getBool(_kNightEnabled) ?? NightSchedule.fallback.enabled,
      start: _store.getInt(_kNightStart) ?? NightSchedule.fallback.start,
      end: _store.getInt(_kNightEnd) ?? NightSchedule.fallback.end,
    );
    _isNightNow = _nightSchedule.isNightAt(_clock());
    _armScheduleTimer();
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
  static const _kQuranFont = 'settings.quranFont';
  static const _kReaderLineHeight = 'settings.readerLineHeight';
  static const _kNightEnabled = 'settings.nightSchedule.enabled';
  static const _kNightStart = 'settings.nightSchedule.start';
  static const _kNightEnd = 'settings.nightSchedule.end';

  /// Line height of the Quran text; athkar are set [athkarLeadingOffset] tighter.
  static const defaultReaderLineHeight = 2.1;
  static const readerLineHeightRange = (min: 1.6, max: 2.4);
  static const athkarLeadingOffset = 0.2;

  static const defaultScale = 1.0;
  static const readerScaleRange = (min: 0.8, max: 2.0);
  static const appScaleRange = (min: 0.85, max: 1.4);

  final PreferencesStore _store;
  final DateTime Function() _clock;
  Timer? _scheduleTimer;

  late QuranFont _quranFont;
  late double _readerLineHeight;
  late NightSchedule _nightSchedule;
  late bool _isNightNow;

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

  QuranFont get quranFont => _quranFont;

  /// Line height (multiple of the font size) of Quran text in the reader.
  double get readerLineHeight => _readerLineHeight;

  NightSchedule get nightSchedule => _nightSchedule;

  /// True while the night schedule forces the dark theme.
  bool get isNightScheduleActive => _isNightNow;

  /// The night schedule overrides the chosen appearance inside its window.
  ThemeMode get themeMode => _isNightNow ? ThemeMode.dark : switch (_appearance) {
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

  void setQuranFont(QuranFont value) =>
      _update(() => _quranFont = value, () => _store.setString(_kQuranFont, value.name));

  void setReaderLineHeight(double value) {
    final v = value.clamp(readerLineHeightRange.min, readerLineHeightRange.max).toDouble();
    _update(() => _readerLineHeight = v, () => _store.setDouble(_kReaderLineHeight, v));
  }

  void setNightSchedule(NightSchedule value) {
    _update(
      () {
        _nightSchedule = value;
        _isNightNow = value.isNightAt(_clock());
      },
      () => Future.wait([
        _store.setBool(_kNightEnabled, value.enabled),
        _store.setInt(_kNightStart, value.start),
        _store.setInt(_kNightEnd, value.end),
      ]),
    );
    _armScheduleTimer();
  }

  /// Re-checks the night window against the clock; call on app resume, since timers
  /// do not fire while the process is suspended.
  void reevaluateNightSchedule() {
    final now = _nightSchedule.isNightAt(_clock());
    if (now != _isNightNow) {
      _isNightNow = now;
      notifyListeners();
    }
    _armScheduleTimer();
  }

  /// Wakes up at the next window boundary (start or end) to flip the theme on time.
  void _armScheduleTimer() {
    _scheduleTimer?.cancel();
    final now = _clock();
    final next = _nightSchedule.nextBoundaryAfter(now);
    _scheduleTimer = next == null ? null : Timer(next.difference(now), reevaluateNightSchedule);
  }

  @override
  void dispose() {
    _scheduleTimer?.cancel();
    super.dispose();
  }

  void resetFontSizes() {
    setReaderScale(defaultScale);
    setAppScale(defaultScale);
    setReaderLineHeight(defaultReaderLineHeight);
  }

  void _update(VoidCallback apply, Future<void> Function() persist) {
    apply();
    notifyListeners();
    persist();
  }
}
