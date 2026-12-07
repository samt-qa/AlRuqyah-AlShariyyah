import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/features/progress/progress_controller.dart';

import '../helpers/memory_store.dart';

void main() {
  const a = ItemKey(volumeId: 2, section: 0, block: 1);
  const b = ItemKey(volumeId: 2, section: 3, block: 0);
  const other = ItemKey(volumeId: 4, section: 0, block: 0);

  test('starts empty', () async {
    final progress = ProgressController(await memoryStore());
    expect(progress.lastVolumeId, isNull);
    expect(progress.isRead(a), isFalse);
    expect(progress.readCount(2), 0);
  });

  test('toggle marks and unmarks, counting per volume', () async {
    final progress = ProgressController(await memoryStore());
    var notified = 0;
    progress.addListener(() => notified++);

    expect(progress.toggle(a), isTrue);
    progress.setRead(b, read: true);
    progress.setRead(other, read: true);
    expect(progress.readCount(2), 2);
    expect(progress.readCount(4), 1);

    expect(progress.toggle(a), isFalse);
    expect(progress.isRead(a), isFalse);
    expect(progress.readCount(2), 1);
    expect(notified, 4);
  });

  test('setting the same state again is a no-op', () async {
    final progress = ProgressController(await memoryStore())..setRead(a, read: true);
    var notified = 0;
    progress.addListener(() => notified++);
    progress.setRead(a, read: true);
    expect(notified, 0);
  });

  test('item listeners hear each change', () async {
    final progress = ProgressController(await memoryStore());
    final events = <(String, bool)>[];
    void listener(ItemKey key, bool read) => events.add((key.id, read));
    progress
      ..addItemListener(listener)
      ..toggle(a)
      ..toggle(a)
      ..removeItemListener(listener)
      ..toggle(b);
    expect(events, [('2:0:1', true), ('2:0:1', false)]);
  });

  test('resetVolume clears only that volume', () async {
    final progress = ProgressController(await memoryStore())
      ..setRead(a, read: true)
      ..setRead(other, read: true)
      ..resetVolume(2);
    expect(progress.readCount(2), 0);
    expect(progress.readCount(4), 1);
  });

  test('read items and last opened volume persist across restarts', () async {
    final store = await memoryStore();
    ProgressController(store)
      ..setRead(a, read: true)
      ..markOpened(2);

    final restarted = ProgressController(store);
    expect(restarted.isRead(a), isTrue);
    expect(restarted.lastVolumeId, 2);
  });
}
