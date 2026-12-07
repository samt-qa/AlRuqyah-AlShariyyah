import '../../data/storage/preferences_store.dart';
import '../support/app_info.dart';
import 'backup_codec.dart';

/// Captures and restores every app preference generically, so data added by any feature
/// (progress, favorites, settings, counters, reminders…) is backed up without changes here.
class BackupService {
  BackupService(this._store, {DateTime Function()? clock, this.excludedPrefixes = defaultExcludedPrefixes})
      : _clock = clock ?? DateTime.now;

  /// Keys that are device-specific or transient and must not travel between devices.
  /// Add a prefix here for caches, download paths or one-off flags.
  static const defaultExcludedPrefixes = <String>{'backup.', 'cache.'};

  final PreferencesStore _store;
  final DateTime Function() _clock;
  final Set<String> excludedPrefixes;

  bool _isBackedUp(String key) => !excludedPrefixes.any(key.startsWith);

  BackupSnapshot capture() => BackupSnapshot(
        appVersion: AppInfo.version,
        createdAt: _clock(),
        entries: {
          for (final key in _store.keys.where(_isBackedUp))
            if (_store.read(key) case final Object value) key: value,
        },
      );

  String exportJson() => BackupCodec.encode(capture());

  /// Suggested file name, e.g. `ruqya-backup-2026-12-07.json`.
  String fileName() {
    final d = _clock();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'ruqya-backup-${d.year}-${two(d.month)}-${two(d.day)}.json';
  }

  /// Replaces current data with [snapshot]: keys absent from the backup are removed.
  /// Controllers must reload afterwards.
  Future<void> restore(BackupSnapshot snapshot) async {
    final incoming = {
      for (final MapEntry(:key, :value) in snapshot.entries.entries)
        if (_isBackedUp(key)) key: value,
    };
    final stale = _store.keys.where((key) => _isBackedUp(key) && !incoming.containsKey(key)).toList();
    await Future.wait([
      for (final key in stale) _store.remove(key),
      for (final MapEntry(:key, :value) in incoming.entries) _store.write(key, value),
    ]);
  }
}
