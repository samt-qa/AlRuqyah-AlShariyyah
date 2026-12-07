import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/repositories/content_repository.dart';
import 'data/storage/preferences_store.dart';
import 'features/audio/audio_providers.dart';
import 'features/backup/data_reload_scope.dart';
import 'features/reminders/reminder_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await PreferencesStore.open();
  await ReminderNotifications.instance.initialize();
  await initBackgroundAudio();
  runApp(DataReloadScope(store: store, child: RuqyaApp(store: store, repository: ContentRepository())));
}
