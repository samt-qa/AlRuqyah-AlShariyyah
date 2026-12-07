import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/features/favorites/favorites_controller.dart';

import '../helpers/memory_store.dart';

void main() {
  const a = ItemKey(volumeId: 1, section: 0, block: 2);
  const b = ItemKey(volumeId: 3, section: 1, block: 0);

  test('starts empty', () async {
    final favorites = FavoritesController(await memoryStore());
    expect(favorites.isEmpty, isTrue);
  });

  test('toggles volumes and items, newest first', () async {
    final favorites = FavoritesController(await memoryStore());
    expect(favorites.toggleVolume(5), isTrue);
    expect(favorites.toggleVolume(7), isTrue);
    expect(favorites.toggleItem(a), isTrue);
    expect(favorites.toggleItem(b), isTrue);

    expect(favorites.volumes, [7, 5]);
    expect(favorites.items, [b, a]);

    expect(favorites.toggleVolume(5), isFalse);
    expect(favorites.hasVolume(5), isFalse);
    expect(favorites.toggleItem(b), isFalse);
    expect(favorites.items, [a]);
  });

  test('remove and restore at the original position (undo)', () async {
    final favorites = FavoritesController(await memoryStore())
      ..toggleItem(a)
      ..toggleItem(b);
    final index = favorites.items.indexOf(a);
    favorites.removeItem(a);
    expect(favorites.hasItem(a), isFalse);

    favorites.restoreItem(a, index);
    expect(favorites.items, [b, a]);
    favorites.restoreItem(a, 0);
    expect(favorites.items, [b, a], reason: 'already saved: ignored');
  });

  test('exposed lists are read-only', () async {
    final favorites = FavoritesController(await memoryStore())..toggleVolume(1);
    expect(() => favorites.volumes.add(2), throwsUnsupportedError);
  });

  test('persists across restarts and skips malformed entries', () async {
    final store = await memoryStore({
      'favorites.volumes': ['4', 'x'],
      'favorites.items': ['1:0:2', 'bad'],
    });
    final favorites = FavoritesController(store);
    expect(favorites.volumes, [4]);
    expect(favorites.items, [a]);

    favorites.toggleVolume(9);
    expect(FavoritesController(store).volumes, [9, 4]);
  });
}
