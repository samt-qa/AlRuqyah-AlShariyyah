import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../../data/models/catalog.dart';
import '../../data/repositories/content_repository.dart';
import '../progress/progress_controller.dart';
import 'daily_passage.dart';
import 'home_widgets_strings.dart';

/// Pushes app data to the Android home-screen widgets (see android/.../widget/*.kt).
///
/// Every key below is read by the Kotlin providers: keep both sides in sync.
class HomeWidgetsService {
  HomeWidgetsService(this._repository);

  static const _dailyProvider = 'com.mawsoaa.ruqya.widget.DailyPassageWidgetProvider';
  static const _continueProvider = 'com.mawsoaa.ruqya.widget.ContinueReadingWidgetProvider';

  static const _kDailyPassages = 'daily_passages';
  static const _kContinueVolumeId = 'continue_volume_id';
  static const _kContinueTitle = 'continue_title';
  static const _kContinueProgress = 'continue_progress';
  static const _kContinuePercent = 'continue_percent';

  /// Passages are precomputed for this many days, so the widget keeps changing daily
  /// (it refreshes hourly on its own) even when the app is not opened.
  static const daysAhead = 7;

  /// Widgets are implemented for Android only (no iOS WidgetKit extension).
  static bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Deep link carried by widget taps: `ruqya://volume/27`.
  static int? volumeIdOf(Uri? uri) {
    if (uri == null || uri.scheme != 'ruqya' || uri.host != 'volume') return null;
    return int.tryParse(uri.pathSegments.firstOrNull ?? '');
  }

  final ContentRepository _repository;
  int? _dailyComputedForDay;
  String? _lastContinueSignature;

  /// Recomputes the daily passages at most once per calendar day.
  Future<void> updateDailyPassage(Catalog catalog, DateTime now) async {
    final today = DailyPassagePicker.dayNumber(now);
    if (_dailyComputedForDay == today) return;

    final ids = [for (final group in catalog.groups) for (final v in group.volumes) v.id];
    if (ids.isEmpty) return;

    final entries = <String, Object>{};
    for (var i = 0; i < daysAhead; i++) {
      final date = DateTime(now.year, now.month, now.day + i);
      final volume = await _repository.volume(DailyPassagePicker.volumeIdFor(date, ids));
      final passage = DailyPassagePicker.pick(volume, date, volumeCount: ids.length);
      if (passage != null) entries[_dateKey(date)] = passage.toJson();
    }

    await HomeWidget.saveWidgetData<String>(_kDailyPassages, jsonEncode(entries));
    await HomeWidget.updateWidget(qualifiedAndroidName: _dailyProvider);
    _dailyComputedForDay = today;
  }

  /// Mirrors the last opened volume and its reading progress; no-op when unchanged.
  Future<void> updateContinueReading(Catalog catalog, ProgressController progress) async {
    final lastId = progress.lastVolumeId;
    final summary = lastId == null ? null : catalog.volumeById(lastId);
    final done = summary == null ? 0 : progress.readCount(summary.id).clamp(0, summary.totalItems);
    final total = summary?.totalItems ?? 0;
    final percent = total == 0 ? 0 : (done * 100 / total).round();

    final signature = '${summary?.id}:$done:$total';
    if (signature == _lastContinueSignature) return;

    await Future.wait([
      HomeWidget.saveWidgetData<int>(_kContinueVolumeId, summary?.id),
      HomeWidget.saveWidgetData<String>(_kContinueTitle, summary?.title),
      HomeWidget.saveWidgetData<String>(
        _kContinueProgress,
        summary == null ? null : HomeWidgetsStrings.progress(done, total, percent),
      ),
      HomeWidget.saveWidgetData<int>(_kContinuePercent, summary == null ? null : percent),
    ]);
    await HomeWidget.updateWidget(qualifiedAndroidName: _continueProvider);
    _lastContinueSignature = signature;
  }

  /// `yyyy-MM-dd`, the format the Kotlin provider looks up for "today".
  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
