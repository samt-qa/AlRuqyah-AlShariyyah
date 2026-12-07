import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../core/utils/arabic_numbers.dart';
import '../../data/models/item_key.dart';
import '../../data/storage/preferences_store.dart';
import 'data/playlist_layout.dart';
import 'data/recitation_source.dart';
import 'data/reciter.dart';

/// Plays Quran passages ayah by ayah, in the background, with passage and playlist repetition.
///
/// The whole queue is handed to the player as one playlist so playback keeps going with the
/// screen off; local downloads are used when present, otherwise ayat are streamed.
class RecitationController extends ChangeNotifier {
  RecitationController(this._store, this._storage, {AudioPlayer? player}) : _player = player ?? AudioPlayer() {
    _reciter = Reciter.byFolder(_store.getString(_kReciter));
    final repeat = _store.getInt(_kRepeat);
    _repeat = repeatOptions.contains(repeat) ? repeat! : 1;
    _loopPlaylist = _store.getBool(_kLoop) ?? false;
    _subscriptions = [
      _player.playerStateStream.listen(_onPlayerState),
      _player.currentIndexStream.listen(_onIndex),
    ];
  }

  static const _kReciter = 'audio.reciter';
  static const _kRepeat = 'audio.repeat';
  static const _kLoop = 'audio.loopPlaylist';

  final PreferencesStore _store;
  final AudioStorage _storage;
  final AudioPlayer _player;
  late final List<StreamSubscription<Object?>> _subscriptions;
  bool _sessionReady = false;

  late Reciter _reciter;
  late int _repeat;
  late bool _loopPlaylist;

  List<RecitationPassage> _queue = const [];
  String _album = '';
  PlaylistLayout? _layout;
  int? _current;

  /// Playlist index we navigated to ourselves, so it is not mistaken for natural progress.
  int? _expectedIndex;

  // Last player state notified to listeners.
  bool _wasPlaying = false;
  ProcessingState? _lastState;

  Reciter get reciter => _reciter;

  /// Times each passage is recited ([repeatForever] = until the user moves on).
  int get repeat => _repeat;

  bool get loopPlaylist => _loopPlaylist;

  /// Whether a queue is loaded (the mini player is shown).
  bool get isActive => _queue.isNotEmpty;

  bool get isPlaying => _player.playing;

  bool get isLoading => switch (_player.processingState) {
        ProcessingState.loading || ProcessingState.buffering => true,
        _ => false,
      };

  RecitationPassage? get currentPassage => _current == null || !isActive ? null : _queue[_current!];

  ItemKey? get currentKey => currentPassage?.key;

  /// 1-based position of the current passage and the queue length, for the player label.
  ({int index, int count}) get position => (index: (_current ?? 0) + 1, count: _queue.length);

  /// Title of the queue (the volume), shown as the album in the media notification.
  String get album => _album;

  bool get hasPrevious => (_current ?? 0) > 0;

  bool get hasNext => (_current ?? 0) < _queue.length - 1 || _loopPlaylist;

  /// Playback failures (e.g. streaming while offline) for the UI to report.
  Stream<PlayerException> get errors => _player.errorStream;

  // ---------------------------------------------------------------------------
  // Preferences

  void setReciter(Reciter value) {
    if (value == _reciter) return;
    _reciter = value;
    notifyListeners();
    _store.setString(_kReciter, value.folder);
  }

  /// Applies to the next playback, and reloads the current one from its passage.
  Future<void> setRepeat(int value) async {
    if (value == _repeat || !repeatOptions.contains(value)) return;
    _repeat = value;
    notifyListeners();
    unawaited(_store.setInt(_kRepeat, value));
    if (isActive) await _reload();
  }

  Future<void> setLoopPlaylist(bool value) async {
    if (value == _loopPlaylist) return;
    _loopPlaylist = value;
    notifyListeners();
    unawaited(_store.setBool(_kLoop, value));
    await _player.setLoopMode(_loopMode);
  }

  // ---------------------------------------------------------------------------
  // Playback

  /// Recites [passages] in order, starting from [startAt]. Throws [PlayerException] when the
  /// first ayah cannot be loaded.
  Future<void> play(List<RecitationPassage> passages, {required String album, int startAt = 0}) async {
    if (passages.isEmpty) return;
    _queue = List.unmodifiable(passages);
    _album = album;
    await _load(startAt.clamp(0, passages.length - 1));
  }

  /// Plays or pauses [passage]: toggles when it is the current one, otherwise starts it alone.
  Future<void> togglePassage(RecitationPassage passage, {required String album}) {
    if (passage.key == currentKey) return togglePlayPause();
    return play([passage], album: album);
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) return _player.pause();
    // After an error the player is idle and must be prepared again.
    if (_player.processingState == ProcessingState.idle) return _reload();
    unawaited(_player.play());
  }

  Future<void> next() => _skipTo((_current ?? 0) + 1);

  Future<void> previous() => _skipTo((_current ?? 0) - 1);

  Future<void> stop() async {
    _queue = const [];
    _layout = null;
    _current = null;
    _expectedIndex = null;
    notifyListeners();
    await _player.stop();
  }

  Future<void> _reload() async {
    if (isActive) await _load(_current ?? 0);
  }

  Future<void> _load(int passage) async {
    await _ensureSession();
    final queue = _queue;
    final reciter = _reciter;
    final layout = PlaylistLayout([for (final p in queue) p.block.ayat.length], repeat: _repeat);
    final sources = <AudioSource>[];
    for (final p in queue) {
      final tracks = [
        for (final ref in p.ayat) (ref: ref, uri: await _storage.uriFor(reciter, ref)),
      ];
      for (var copy = 0; copy < layout.copies; copy++) {
        for (final t in tracks) {
          sources.add(AudioSource.uri(
            t.uri,
            tag: MediaItem(
              id: '${p.key.id}/$copy/${t.ref.ayah}',
              title: '${p.block.surah} ﴿${t.ref.ayah.toArabicDigits}﴾',
              album: _album,
              artist: reciter.name,
            ),
          ));
        }
      }
    }

    if (!identical(queue, _queue)) return; // Replaced or stopped while resolving files.
    _layout = layout;
    _current = passage;
    _expectedIndex = layout.starts[passage];
    notifyListeners();
    try {
      await _player.setLoopMode(_loopMode);
      await _player.setAudioSources(sources, initialIndex: layout.starts[passage]);
    } on PlayerInterruptedException {
      return; // A newer load replaced this one.
    } catch (_) {
      await stop();
      rethrow;
    }
    unawaited(_player.play());
  }

  Future<void> _skipTo(int passage) async {
    final layout = _layout;
    if (layout == null) return;
    if (passage >= _queue.length) {
      if (!_loopPlaylist) return;
      passage = 0;
    }
    if (passage < 0) passage = 0;
    final index = layout.starts[passage];
    _expectedIndex = index;
    _current = passage;
    notifyListeners();
    await _player.seek(Duration.zero, index: index);
    if (!_player.playing) unawaited(_player.play());
  }

  /// An endless passage repeat relies on looping too, so the last passage wraps onto itself.
  LoopMode get _loopMode => _loopPlaylist || _repeat == repeatForever ? LoopMode.all : LoopMode.off;

  Future<void> _ensureSession() async {
    if (_sessionReady) return;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
    _sessionReady = true;
  }

  void _onIndex(int? index) {
    final layout = _layout;
    if (index == null || layout == null || index >= layout.length) return;
    final passage = layout.passageAt(index);

    if (index == _expectedIndex) {
      _expectedIndex = null;
    } else if (_repeat == repeatForever && _current != null && passage != _current) {
      // Natural progress past the passage: go back to its first ayah.
      final start = layout.starts[_current!];
      _expectedIndex = start;
      unawaited(_player.seek(Duration.zero, index: start));
      return;
    }

    if (passage != _current) {
      _current = passage;
      notifyListeners();
    }
  }

  void _onPlayerState(PlayerState state) {
    if (state.processingState == ProcessingState.completed && isActive) {
      unawaited(stop());
      return;
    }
    if (state.playing != _wasPlaying || state.processingState != _lastState) {
      _wasPlaying = state.playing;
      _lastState = state.processingState;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
