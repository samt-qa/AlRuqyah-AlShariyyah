import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder.dart';
import 'reminders_strings.dart';

/// What [RemindersController] needs from the platform, so it can be faked in tests.
abstract interface class ReminderScheduler {
  /// Asks for permission to post notifications (Android 13+ / iOS). True when allowed.
  Future<bool> requestPermission();

  Future<void> schedule(Reminder reminder);

  Future<void> cancel(int id);
}

/// Daily local notifications via flutter_local_notifications.
///
/// Scheduling is inexact (`inexactAllowWhileIdle`) so no exact-alarm permission is needed; the
/// plugin's boot receiver restores the schedule after a restart. Taps are exposed as volume ids:
/// [takeLaunchVolume] for a cold start, [taps] while the app is running.
class ReminderNotifications implements ReminderScheduler {
  ReminderNotifications._();

  static final instance = ReminderNotifications._();

  /// Monochrome status-bar icon (android/app/src/main/res/drawable/ic_stat_reminder.xml).
  static const _icon = 'ic_stat_reminder';
  static const _channelId = 'daily_reminders';

  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<int>.broadcast();
  bool _ready = false;
  int? _launchVolume;

  /// Volume ids of reminders tapped while the app is alive.
  Stream<int> get taps => _taps.stream;

  static bool get _supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Call once before `runApp`. Never throws: reminders are a convenience, not a startup blocker.
  Future<void> initialize() async {
    if (_ready || !_supported) return;
    try {
      tz_data.initializeTimeZones();
      await _setLocalTimeZone();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_icon),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final volume = Reminder.volumeFromPayload(response.payload);
          if (volume != null) _taps.add(volume);
        },
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _launchVolume = Reminder.volumeFromPayload(launch!.notificationResponse?.payload);
      }
      _ready = true;
    } catch (error, stack) {
      debugPrint('Reminders unavailable: $error\n$stack');
    }
  }

  /// The volume whose reminder launched the app, returned only once.
  int? takeLaunchVolume() {
    final volume = _launchVolume;
    _launchVolume = null;
    return volume;
  }

  Future<void> _setLocalTimeZone() async {
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Unknown identifier: keep the package default (UTC) rather than failing.
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> schedule(Reminder reminder) async {
    if (!_ready) return;
    await _plugin.zonedSchedule(
      id: reminder.id,
      title: reminder.title,
      body: reminder.body,
      payload: reminder.payload,
      scheduledDate: reminder.nextOccurrence(tz.TZDateTime.now(tz.local)),
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          RemindersStrings.channelName,
          channelDescription: RemindersStrings.channelDescription,
          icon: _icon,
          category: AndroidNotificationCategory.reminder,
          styleInformation: BigTextStyleInformation(reminder.body),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (_ready) await _plugin.cancel(id: id);
  }
}
