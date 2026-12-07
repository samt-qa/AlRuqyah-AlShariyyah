import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Why a backup file was rejected.
enum BackupError {
  /// Not valid JSON, or not a JSON object.
  unreadable,

  /// Valid JSON but not a backup made by this app.
  foreign,

  /// Made by a newer app version whose format this one does not know.
  tooNew,

  /// Right format, but an entry is missing or has an invalid type.
  corrupted,
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.error, [this.detail]);

  final BackupError error;
  final String? detail;

  @override
  String toString() => 'BackupFormatException(${error.name}${detail == null ? '' : ': $detail'})';
}

/// A point-in-time copy of the app's stored preferences.
@immutable
class BackupSnapshot {
  BackupSnapshot({required Map<String, Object> entries, required this.appVersion, required this.createdAt})
      : entries = Map.unmodifiable(entries);

  /// Raw preference values: String, bool, int, double or `List<String>`.
  final Map<String, Object> entries;
  final String appVersion;
  final DateTime createdAt;
}

/// Versioned JSON format of backup files.
///
/// Each value is stored with an explicit type tag, so ints and doubles (and string lists)
/// survive the round trip exactly regardless of how the JSON is re-encoded:
/// ```json
/// {"format": "ruqya-backup", "schema": 1, "appVersion": "1.0.0", "createdAt": "...",
///  "data": {"settings.haptics": {"type": "bool", "value": true}}}
/// ```
abstract final class BackupCodec {
  static const format = 'ruqya-backup';
  static const schema = 1;

  static const _kFormat = 'format';
  static const _kSchema = 'schema';
  static const _kAppVersion = 'appVersion';
  static const _kCreatedAt = 'createdAt';
  static const _kData = 'data';
  static const _kType = 'type';
  static const _kValue = 'value';

  static String encode(BackupSnapshot snapshot) {
    final keys = snapshot.entries.keys.toList()..sort();
    return const JsonEncoder.withIndent('  ').convert({
      _kFormat: format,
      _kSchema: schema,
      _kAppVersion: snapshot.appVersion,
      _kCreatedAt: snapshot.createdAt.toUtc().toIso8601String(),
      _kData: {for (final key in keys) key: _encodeValue(key, snapshot.entries[key]!)},
    });
  }

  /// Parses and validates [source]; throws [BackupFormatException] when it is not a usable backup.
  static BackupSnapshot decode(String source) {
    final Object? root;
    try {
      root = jsonDecode(source);
    } on FormatException catch (e) {
      throw BackupFormatException(BackupError.unreadable, e.message);
    }
    if (root is! Map<String, dynamic>) throw const BackupFormatException(BackupError.unreadable);
    if (root[_kFormat] != format) throw const BackupFormatException(BackupError.foreign);

    final version = root[_kSchema];
    if (version is! int || version < 1) throw const BackupFormatException(BackupError.corrupted, _kSchema);
    if (version > schema) throw const BackupFormatException(BackupError.tooNew);

    final appVersion = root[_kAppVersion];
    final createdAt = root[_kCreatedAt] is String ? DateTime.tryParse(root[_kCreatedAt] as String) : null;
    final data = root[_kData];
    if (appVersion is! String || createdAt == null || data is! Map<String, dynamic>) {
      throw const BackupFormatException(BackupError.corrupted);
    }

    return BackupSnapshot(
      appVersion: appVersion,
      createdAt: createdAt,
      entries: {for (final MapEntry(:key, :value) in data.entries) key: _decodeValue(key, value)},
    );
  }

  static Map<String, Object> _encodeValue(String key, Object value) => switch (value) {
        String() => {_kType: 'string', _kValue: value},
        bool() => {_kType: 'bool', _kValue: value},
        int() => {_kType: 'int', _kValue: value},
        double() => {_kType: 'double', _kValue: value},
        List<String>() => {_kType: 'stringList', _kValue: value},
        _ => throw ArgumentError.value(value, key, 'Unsupported preference type'),
      };

  static Object _decodeValue(String key, Object? entry) {
    if (entry is Map<String, dynamic>) {
      final value = entry[_kValue];
      final decoded = switch ((entry[_kType], value)) {
        ('string', final String v) => v,
        ('bool', final bool v) => v,
        ('int', final int v) => v,
        ('double', final num v) => v.toDouble(),
        ('stringList', final List<dynamic> v) when v.every((e) => e is String) => v.cast<String>().toList(),
        _ => null,
      };
      if (decoded != null) return decoded;
    }
    throw BackupFormatException(BackupError.corrupted, key);
  }
}
