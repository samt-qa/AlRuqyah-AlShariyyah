import 'package:flutter/foundation.dart';

import '../../data/storage/preferences_store.dart';
import 'ayah_texts.dart';

/// The «ترجمة المعاني» preference: which translation (if any) accompanies Quran passages.
class MeaningsController extends ChangeNotifier {
  MeaningsController(this._store)
      : _language = MeaningsLanguage.values.asNameMap()[_store.getString(_key)] ?? MeaningsLanguage.none;

  static const _key = 'settings.meaningsLanguage';

  final PreferencesStore _store;
  MeaningsLanguage _language;

  MeaningsLanguage get language => _language;

  void setLanguage(MeaningsLanguage value) {
    if (value == _language) return;
    _language = value;
    notifyListeners();
    _store.setString(_key, value.name);
  }
}
