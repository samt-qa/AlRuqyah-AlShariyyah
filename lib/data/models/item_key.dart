import 'package:flutter/foundation.dart';

/// Identifies one content item (a Quran passage or a hadith/dua) inside a volume.
/// Shared by progress, favorites and search.
@immutable
class ItemKey {
  const ItemKey({required this.volumeId, required this.section, required this.block});

  /// Parses an id produced by [id]; returns null for malformed input.
  static ItemKey? tryParse(String id) {
    final parts = id.split(':').map(int.tryParse).toList();
    if (parts.length != 3 || parts.contains(null)) return null;
    return ItemKey(volumeId: parts[0]!, section: parts[1]!, block: parts[2]!);
  }

  final int volumeId;
  final int section;
  final int block;

  /// Position inside its volume.
  String get localId => '$section:$block';

  /// Globally unique id: `volume:section:block`.
  String get id => '$volumeId:$localId';

  @override
  bool operator ==(Object other) => other is ItemKey && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
