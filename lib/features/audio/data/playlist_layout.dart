import 'package:flutter/foundation.dart';

/// Repeat value meaning "repeat each passage until the user moves on".
const repeatForever = 0;

/// The repeat choices offered to the user.
const repeatOptions = [1, 3, 7, repeatForever];

/// How passages map onto the flat player playlist: each passage's ayat, repeated [copies] times,
/// laid out one after another.
@immutable
class PlaylistLayout {
  const PlaylistLayout._(this.copies, this.starts, this.length);

  factory PlaylistLayout(List<int> ayatPerPassage, {required int repeat}) {
    assert(ayatPerPassage.isNotEmpty && ayatPerPassage.every((n) => n > 0));
    // An endless repeat is laid out once; the controller loops it.
    final copies = repeat == repeatForever ? 1 : repeat;
    final starts = <int>[];
    var next = 0;
    for (final ayat in ayatPerPassage) {
      starts.add(next);
      next += ayat * copies;
    }
    return PlaylistLayout._(copies, List.unmodifiable(starts), next);
  }

  /// Times each passage appears back to back.
  final int copies;

  /// Playlist index of the first track of each passage.
  final List<int> starts;

  /// Total number of tracks.
  final int length;

  /// The passage that owns playlist [index].
  int passageAt(int index) {
    var low = 0;
    var high = starts.length - 1;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (starts[mid] <= index) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low;
  }
}
