import 'dart:convert';

import 'package:flutter/services.dart';

import 'ayah_texts.dart';

/// Lazily loads bundled tafsir / translation files; each file is parsed once and cached.
class TafsirRepository {
  TafsirRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final _cache = <String, Future<AyahTexts>>{};

  Future<AyahTexts> load(AyahTextSource source) => _cache[source.assetPath] ??= _read(source.assetPath);

  Future<AyahTexts> _read(String path) async {
    final raw = await _bundle.loadString(path, cache: false);
    return AyahTexts.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
