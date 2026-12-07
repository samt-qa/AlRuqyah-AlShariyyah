import 'package:ruqya/data/storage/preferences_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A [PreferencesStore] over in-memory preferences seeded with [values].
Future<PreferencesStore> memoryStore([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return PreferencesStore.open();
}
