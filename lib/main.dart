import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/repositories/content_repository.dart';
import 'data/storage/preferences_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await PreferencesStore.open();
  runApp(RuqyaApp(store: store, repository: ContentRepository()));
}
