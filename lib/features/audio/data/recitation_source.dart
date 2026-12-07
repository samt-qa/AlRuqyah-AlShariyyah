import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../../data/models/item_key.dart';
import '../../../data/models/volume.dart';
import 'reciter.dart';
import '../../../data/quran/surah_index.dart';

/// One ayah recording, addressed the way everyayah.com names its files (`SSSAAA.mp3`).
@immutable
class AyahRef {
  const AyahRef(this.surah, this.ayah);

  final int surah;
  final int ayah;

  static const _host = 'https://everyayah.com/data';

  /// `002255.mp3` for Al-Baqarah 255.
  String get fileName => '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  Uri remoteUri(Reciter reciter) => Uri.parse('$_host/${reciter.folder}/$fileName');

  @override
  bool operator ==(Object other) => other is AyahRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);
}

/// A Quran passage of the reader that can be recited.
@immutable
class RecitationPassage {
  const RecitationPassage({required this.key, required this.block, required this.surah});

  /// Wraps [block]; null when its surah name is unknown.
  static RecitationPassage? of(ItemKey key, QuranBlock block) {
    final surah = SurahIndex.numberOf(block.surah);
    return surah == null ? null : RecitationPassage(key: key, block: block, surah: surah);
  }

  final ItemKey key;
  final QuranBlock block;
  final int surah;

  List<AyahRef> get ayat => [for (final ayah in block.ayat) AyahRef(surah, ayah.number)];

  /// «سورة البقرة · الآية ٢٥٥», used in the player and the media notification.
  String get title => '${block.surah} · ${block.range}';
}

/// Every recitable passage of [volume], in reading order.
List<RecitationPassage> passagesOf(Volume volume) => [
      for (final (s, section) in volume.sections.indexed)
        for (final (b, block) in section.blocks.indexed)
          if (block is QuranBlock)
            ?RecitationPassage.of(ItemKey(volumeId: volume.id, section: s, block: b), block),
    ];

/// Where downloaded recitations live: `<documents>/recitations/<reciter folder>/SSSAAA.mp3`.
class AudioStorage {
  AudioStorage({Future<Directory> Function()? baseDirectory})
      : _baseDirectory = baseDirectory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _baseDirectory;
  Future<Directory>? _root;

  static const _folder = 'recitations';

  Future<Directory> get root => _root ??= _baseDirectory().then((d) => Directory('${d.path}/$_folder'));

  Future<Directory> reciterDirectory(Reciter reciter) async => Directory('${(await root).path}/${reciter.folder}');

  Future<File> fileFor(Reciter reciter, AyahRef ref) async =>
      File('${(await reciterDirectory(reciter)).path}/${ref.fileName}');

  /// The local file when downloaded, otherwise the everyayah.com stream.
  Future<Uri> uriFor(Reciter reciter, AyahRef ref) async {
    final file = await fileFor(reciter, ref);
    return file.existsSync() ? file.uri : ref.remoteUri(reciter);
  }
}
