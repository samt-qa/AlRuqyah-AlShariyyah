import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/features/backup/backup_codec.dart';
import 'package:ruqya/features/backup/backup_service.dart';
import 'package:ruqya/features/favorites/favorites_controller.dart';
import 'package:ruqya/features/progress/progress_controller.dart';
import 'package:ruqya/features/support/app_info.dart';

import '../helpers/memory_store.dart';

void main() {
  final now = DateTime(2026, 3, 4, 10);

  test('captures every app key except excluded prefixes', () async {
    final store = await memoryStore({
      'settings.appearance': 'dark',
      'progress.v2.3': ['0:1'],
      'reminders.v1': '[]',
      'backup.lastExport': 'x',
      'cache.audio': 'y',
    });
    final snapshot = BackupService(store, clock: () => now).capture();

    expect(snapshot.entries.keys, unorderedEquals(['settings.appearance', 'progress.v2.3', 'reminders.v1']));
    expect(snapshot.appVersion, AppInfo.version);
    expect(snapshot.createdAt, now);
  });

  test('export → restore on another device reproduces the data and replaces the old', () async {
    final source = await memoryStore({
      'settings.haptics': false,
      'settings.readerScale': 1.3,
      'progress.lastVolume': 5,
      'progress.v2.5': ['0:0', '1:2'],
      'favorites.items': ['5:1:2'],
    });
    final json = BackupService(source, clock: () => now).exportJson();

    final target = await memoryStore({'favorites.volumes': ['9'], 'progress.v2.1': ['0:0'], 'cache.audio': 'keep'});
    await BackupService(target).restore(BackupCodec.decode(json));

    expect(target.getBool('settings.haptics'), false);
    expect(target.getDouble('settings.readerScale'), 1.3);
    expect(target.getStringList('favorites.volumes'), isEmpty, reason: 'replaced, not merged');
    expect(target.getStringList('progress.v2.1'), isEmpty);
    expect(target.read('cache.audio'), 'keep', reason: 'excluded keys are left alone');

    final progress = ProgressController(target);
    expect(progress.lastVolumeId, 5);
    expect(progress.readCount(5), 2);
    expect(FavoritesController(target).hasItem(const ItemKey(volumeId: 5, section: 1, block: 2)), isTrue);
  });

  test('restore signals a data replacement only when asked', () async {
    final store = await memoryStore();
    final before = store.revision.value;
    await BackupService(store).restore(BackupService(store, clock: () => now).capture());
    expect(store.revision.value, before);
    store.markReplaced();
    expect(store.revision.value, before + 1);
  });

  test('file name is dated', () async {
    expect(BackupService(await memoryStore(), clock: () => now).fileName(), 'ruqya-backup-2026-03-04.json');
  });
}
