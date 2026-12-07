import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/catalog.dart';
import '../models/volume.dart';

/// Loads the bundled encyclopedia content. Parsed results are cached in memory.
class ContentRepository {
  ContentRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  Future<Catalog>? _catalog;
  final _volumes = <int, Future<Volume>>{};

  Future<Catalog> catalog() => _catalog ??= _load('assets/data/catalog.json').then(Catalog.fromJson);

  Future<Volume> volume(int id) => _volumes[id] ??=
      _load('assets/data/volume_${id.toString().padLeft(2, '0')}.json').then(Volume.fromJson);

  Future<Map<String, dynamic>> _load(String path) async {
    final raw = await _bundle.loadString(path);
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}
