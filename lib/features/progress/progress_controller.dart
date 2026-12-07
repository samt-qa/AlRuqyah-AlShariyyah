import 'package:flutter/foundation.dart';

import '../../data/models/item_key.dart';
import '../../data/storage/preferences_store.dart';

export '../../data/models/item_key.dart';

/// Called after a single item's read state changes.
typedef ItemReadListener = void Function(ItemKey key, bool read);

/// Tracks which items the user marked as read, per volume, and remembers the last volume opened.
class ProgressController extends ChangeNotifier {
  ProgressController(this._store) : _lastVolumeId = _store.getInt(_kLast);

  static const _kLast = 'progress.lastVolume';
  // v2: progress is tracked per passage (v1 tracked single ayat).
  static String _volumeKey(int id) => 'progress.v2.$id';

  final PreferencesStore _store;
  final _cache = <int, Set<String>>{};
  int? _lastVolumeId;

  int? get lastVolumeId => _lastVolumeId;

  Set<String> _read(int volumeId) =>
      _cache[volumeId] ??= _store.getStringList(_volumeKey(volumeId)).toSet();

  bool isRead(ItemKey key) => _read(key.volumeId).contains(key.localId);

  int readCount(int volumeId) => _read(volumeId).length;

  /// Toggles [key] and returns the new state (true = now read).
  bool toggle(ItemKey key) {
    final nowRead = !isRead(key);
    setRead(key, read: nowRead);
    return nowRead;
  }

  void setRead(ItemKey key, {required bool read}) {
    final set = _read(key.volumeId);
    final changed = read ? set.add(key.localId) : set.remove(key.localId);
    if (!changed) return;
    _persist(key.volumeId);
    for (final listener in List.of(_itemListeners)) {
      listener(key, read);
    }
  }

  final _itemListeners = <ItemReadListener>[];

  /// Observers told whenever a single item is marked or unmarked (e.g. the daily activity log).
  void addItemListener(ItemReadListener listener) => _itemListeners.add(listener);

  void removeItemListener(ItemReadListener listener) => _itemListeners.remove(listener);

  void resetVolume(int volumeId) {
    _read(volumeId).clear();
    _persist(volumeId);
  }

  void markOpened(int volumeId) {
    if (_lastVolumeId == volumeId) return;
    _lastVolumeId = volumeId;
    _store.setInt(_kLast, volumeId);
    notifyListeners();
  }

  void _persist(int volumeId) {
    notifyListeners();
    _store.setStringList(_volumeKey(volumeId), _read(volumeId).toList());
  }
}
