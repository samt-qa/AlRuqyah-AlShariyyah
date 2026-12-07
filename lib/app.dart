import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/content_repository.dart';
import 'data/storage/preferences_store.dart';
import 'features/athkar_counter/repeat_counter_controller.dart';
import 'features/audio/audio_providers.dart';
import 'features/display/widgets/night_schedule_watcher.dart';
import 'features/favorites/favorites_controller.dart';
import 'features/focus_mode/auto_scroll_settings.dart';
import 'features/home_widgets/home_widgets_bridge.dart';
import 'features/progress/progress_controller.dart';
import 'features/reminders/reminder_launch_handler.dart';
import 'features/reminders/reminder_notifications.dart';
import 'features/reminders/reminders_controller.dart';
import 'features/settings/settings_controller.dart';
import 'features/shell/app_shell.dart';
import 'features/streaks/streaks_controller.dart';
import 'features/tafsir/meanings_controller.dart';
import 'features/tafsir/tafsir_repository.dart';

class RuqyaApp extends StatelessWidget {
  const RuqyaApp({super.key, required this.store, required this.repository});

  final PreferencesStore store;
  final ContentRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: store),
        Provider.value(value: repository),
        ChangeNotifierProvider(create: (_) => SettingsController(store)),
        ChangeNotifierProvider(create: (_) => ProgressController(store)),
        ChangeNotifierProvider(lazy: false, create: (c) => StreaksController(store)..attach(c.read<ProgressController>())),
        ChangeNotifierProvider(lazy: false, create: (_) => RemindersController(store, ReminderNotifications.instance)),
        ChangeNotifierProvider(create: (_) => FavoritesController(store)),
        ChangeNotifierProvider(create: (_) => RepeatCounterController(store)),
        ChangeNotifierProvider(create: (_) => AutoScrollSettings(store)),
        Provider(create: (_) => TafsirRepository()),
        ChangeNotifierProvider(create: (_) => MeaningsController(store)),
        ...audioProviders(store, repository),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) => MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: settings.lightTheme,
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          // Global interface scaling, applied on top of the system accessibility setting.
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final systemFactor = media.textScaler.scale(1);
            return MediaQuery(
              data: media.copyWith(textScaler: TextScaler.linear(systemFactor * settings.appScale)),
              child: child!,
            );
          },
          home: const NightScheduleWatcher(
            child: HomeWidgetsBridge(child: ReminderLaunchHandler(child: AppShell())),
          ),
        ),
      ),
    );
  }
}
