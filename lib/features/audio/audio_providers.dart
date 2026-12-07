import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../data/repositories/content_repository.dart';
import '../../data/storage/preferences_store.dart';
import 'audio_strings.dart';
import 'data/recitation_source.dart';
import 'download_controller.dart';
import 'recitation_controller.dart';

/// Prepares background playback (media notification, lock-screen controls). Call once in main.
Future<void> initBackgroundAudio() => JustAudioBackground.init(
      androidNotificationChannelId: 'com.mawsoaa.ruqya.audio',
      androidNotificationChannelName: AudioStrings.notificationChannel,
      androidNotificationOngoing: true,
    );

/// Providers of the recitation feature, sharing one download location.
List<SingleChildWidget> audioProviders(PreferencesStore store, ContentRepository repository) {
  final storage = AudioStorage();
  return [
    ChangeNotifierProvider(create: (_) => RecitationController(store, storage)),
    ChangeNotifierProvider(create: (_) => AudioDownloadController(repository, storage)),
  ];
}
