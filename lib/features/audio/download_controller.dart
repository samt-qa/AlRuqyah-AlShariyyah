import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../data/models/catalog.dart';
import '../../data/repositories/content_repository.dart';
import 'data/recitation_source.dart';
import 'data/reciter.dart';

enum DownloadResult { completed, cancelled, failed, busy }

/// The running download: one volume, or every volume when [volumeId] is null.
class DownloadTask {
  DownloadTask._({required this.reciter, required this.volumeId});

  final Reciter reciter;
  final int? volumeId;

  /// Set when the user cancels, or when one worker fails, so the others stop too.
  bool _stopped = false;
  bool _cancelled = false;
}

/// Downloads per-ayah recitations for offline listening and reports what is on the device.
class AudioDownloadController extends ChangeNotifier {
  AudioDownloadController(this._repository, this._storage, {http.Client Function()? client})
      : _newClient = client ?? http.Client.new;

  final ContentRepository _repository;
  final AudioStorage _storage;
  final http.Client Function() _newClient;

  static const _parallelDownloads = 4;

  Future<void>? _indexing;
  List<VolumeSummary> _volumes = const [];
  final _volumeAyat = <int, List<AyahRef>>{};
  List<AyahRef> _allAyat = const [];

  Reciter? _statsReciter;
  final _present = <AyahRef>{};
  int _usedBytes = 0;

  DownloadTask? _task;
  http.Client? _client;

  /// Volumes that contain Quran passages, in catalog order.
  List<VolumeSummary> get volumes => _volumes;

  DownloadTask? get task => _task;

  /// Disk space used by the reciter last passed to [refresh].
  int get usedBytes => _usedBytes;

  bool get isReady => _statsReciter != null;

  int totalAyat([int? volumeId]) => _ayatOf(volumeId).length;

  int downloadedAyat([int? volumeId]) => _ayatOf(volumeId).where(_present.contains).length;

  bool isComplete([int? volumeId]) => downloadedAyat(volumeId) == totalAyat(volumeId);

  bool isDownloading([int? volumeId]) => _task != null && _task!.volumeId == volumeId;

  List<AyahRef> _ayatOf(int? volumeId) => volumeId == null ? _allAyat : _volumeAyat[volumeId] ?? const [];

  /// Loads the ayat index (once) and scans what [reciter] has on disk.
  Future<void> refresh(Reciter reciter) async {
    await (_indexing ??= _buildIndex());
    final directory = await _storage.reciterDirectory(reciter);
    final files = directory.existsSync()
        ? directory.listSync().whereType<File>().where((f) => f.path.endsWith('.mp3')).toList()
        : const <File>[];
    final names = {for (final f in files) f.uri.pathSegments.last};

    _statsReciter = reciter;
    _present
      ..clear()
      ..addAll(_allAyat.where((ref) => names.contains(ref.fileName)));
    _usedBytes = files.fold(0, (sum, f) => sum + f.lengthSync());
    notifyListeners();
  }

  Future<void> _buildIndex() async {
    final catalog = await _repository.catalog();
    final all = <AyahRef>{};
    final volumes = <VolumeSummary>[];
    for (final summary in catalog.groups.expand((g) => g.volumes)) {
      final volume = await _repository.volume(summary.id);
      final ayat = {for (final p in passagesOf(volume)) ...p.ayat}.toList(growable: false);
      if (ayat.isEmpty) continue;
      volumes.add(summary);
      _volumeAyat[summary.id] = ayat;
      all.addAll(ayat);
    }
    _volumes = List.unmodifiable(volumes);
    _allAyat = List.unmodifiable(all);
  }

  /// Downloads the missing ayat of [volumeId] (or of every volume) for [reciter].
  Future<DownloadResult> download(Reciter reciter, {int? volumeId}) async {
    if (_task != null) return DownloadResult.busy;
    if (_statsReciter != reciter) await refresh(reciter);

    final pending = _ayatOf(volumeId).where((ref) => !_present.contains(ref)).iterator;
    final task = _task = DownloadTask._(reciter: reciter, volumeId: volumeId);
    final client = _client = _newClient();
    notifyListeners();

    var result = DownloadResult.completed;
    try {
      await (await _storage.reciterDirectory(reciter)).create(recursive: true);
      // Workers share one iterator; Dart's single thread makes moveNext/current atomic here.
      Future<void> worker() async {
        while (!task._stopped && pending.moveNext()) {
          await _fetch(client, task, pending.current);
        }
      }

      await Future.wait([for (var i = 0; i < _parallelDownloads; i++) worker()]);
      if (task._cancelled) result = DownloadResult.cancelled;
    } catch (_) {
      result = task._cancelled ? DownloadResult.cancelled : DownloadResult.failed;
    } finally {
      task._stopped = true;
      client.close();
      _client = null;
      _task = null;
      await refresh(reciter);
    }
    return result;
  }

  Future<void> _fetch(http.Client client, DownloadTask task, AyahRef ref) async {
    final file = await _storage.fileFor(task.reciter, ref);
    final part = File('${file.path}.part');
    try {
      final uri = ref.remoteUri(task.reciter);
      final response = await client.send(http.Request('GET', uri));
      if (response.statusCode != HttpStatus.ok) throw http.ClientException('HTTP ${response.statusCode}', uri);
      final sink = part.openWrite();
      try {
        await sink.addStream(response.stream);
      } finally {
        await sink.close();
      }
      await part.rename(file.path);
    } catch (_) {
      task._stopped = true; // Stop the other workers too.
      if (part.existsSync()) await part.delete();
      rethrow;
    }
    if (_statsReciter == task.reciter) _present.add(ref);
    notifyListeners();
  }

  /// Stops the running download; already downloaded ayat are kept.
  void cancel() {
    final task = _task;
    if (task == null) return;
    task
      .._cancelled = true
      .._stopped = true;
    _client?.close(); // Aborts in-flight requests.
  }

  /// Removes the downloaded ayat of [volumeId], or every download of [reciter] when null.
  Future<bool> delete(Reciter reciter, {int? volumeId}) async {
    if (_task?.reciter == reciter) return false;
    if (volumeId == null) {
      final directory = await _storage.reciterDirectory(reciter);
      if (directory.existsSync()) await directory.delete(recursive: true);
    } else {
      for (final ref in _ayatOf(volumeId)) {
        final file = await _storage.fileFor(reciter, ref);
        if (file.existsSync()) await file.delete();
      }
    }
    await refresh(reciter);
    return true;
  }

  @override
  void dispose() {
    cancel();
    super.dispose();
  }
}
