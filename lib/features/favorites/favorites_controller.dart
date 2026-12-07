import 'package:flutter/foundation.dart';

import '../../data/models/item_key.dart';
import '../../data/storage/preferences_store.dart';

export '../../data/models/item_key.dart';

/// Saved volumes and items (newest first), persisted in preferences.
class FavoritesController extends ChangeNotifier {
  FavoritesController(this._store)
      : _volumes = _store.getStringList(_kVolumes).map(int.tryParse).whereType<int>().toList(),
        _items = _store.getStringList(_kItems).map(ItemKey.tryParse).whereType<ItemKey>().toList();

  static const _kVolumes = 'favorites.volumes';
  static const _kItems = 'favorites.items';

  final PreferencesStore _store;
  final List<int> _volumes;
  final List<ItemKey> _items;

  List<int> get volumes => List.unmodifiable(_volumes);
  List<ItemKey> get items => List.unmodifiable(_items);
  bool get isEmpty => _volumes.isEmpty && _items.isEmpty;

  bool hasVolume(int id) => _volumes.contains(id);
  bool hasItem(ItemKey key) => _items.contains(key);

  /// Returns true when the volume is now saved.
  bool toggleVolume(int id) {
    final saved = !_volumes.remove(id);
    if (saved) _volumes.insert(0, id);
    _persistVolumes();
    return saved;
  }

  /// Returns true when the item is now saved.
  bool toggleItem(ItemKey key) {
    final saved = !_items.remove(key);
    if (saved) _items.insert(0, key);
    _persistItems();
    return saved;
  }

  void removeItem(ItemKey key) {
    if (_items.remove(key)) _persistItems();
  }

  void removeVolume(int id) {
    if (_volumes.remove(id)) _persistVolumes();
  }

  /// Re-inserts [key] at [index] (used for undo).
  void restoreItem(ItemKey key, int index) {
    if (_items.contains(key)) return;
    _items.insert(index.clamp(0, _items.length), key);
    _persistItems();
  }

  void _persistVolumes() {
    notifyListeners();
    _store.setStringList(_kVolumes, _volumes.map((e) => '$e').toList());
  }

  void _persistItems() {
    notifyListeners();
    _store.setStringList(_kItems, _items.map((e) => e.id).toList());
  }
}
