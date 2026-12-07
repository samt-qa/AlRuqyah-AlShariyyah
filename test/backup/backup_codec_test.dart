import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/features/backup/backup_codec.dart';

void main() {
  final snapshot = BackupSnapshot(
    appVersion: '1.0.0',
    createdAt: DateTime.utc(2026, 12, 7, 9, 30),
    entries: {
      'settings.appearance': 'dark',
      'settings.haptics': false,
      'progress.lastVolume': 7,
      'settings.readerScale': 1.0,
      'settings.appScale': 1.25,
      'favorites.items': ['1:0:2', '3:1:0'],
      'favorites.volumes': <String>[],
    },
  );

  Matcher rejectsWith(BackupError error) =>
      throwsA(isA<BackupFormatException>().having((e) => e.error, 'error', error));

  Map<String, dynamic> json() => jsonDecode(BackupCodec.encode(snapshot)) as Map<String, dynamic>;

  group('round trip', () {
    test('keeps every value and its exact type', () {
      final decoded = BackupCodec.decode(BackupCodec.encode(snapshot));
      expect(decoded.entries, snapshot.entries);
      expect(decoded.entries['settings.readerScale'], isA<double>());
      expect(decoded.entries['progress.lastVolume'], isA<int>());
      expect(decoded.entries['favorites.items'], isA<List<String>>());
      expect(decoded.appVersion, '1.0.0');
      expect(decoded.createdAt, snapshot.createdAt);
    });

    test('writes format, schema and metadata', () {
      final root = json();
      expect(root['format'], BackupCodec.format);
      expect(root['schema'], BackupCodec.schema);
      expect(root['appVersion'], '1.0.0');
      expect(root['createdAt'], '2026-12-07T09:30:00.000Z');
    });

    test('a whole-number double re-encoded as an int is still restored as a double', () {
      final root = json();
      (root['data'] as Map)['settings.readerScale'] = {'type': 'double', 'value': 1};
      expect(BackupCodec.decode(jsonEncode(root)).entries['settings.readerScale'], 1.0);
    });
  });

  group('validation', () {
    test('rejects non-JSON and non-object files', () {
      expect(() => BackupCodec.decode('not json'), rejectsWith(BackupError.unreadable));
      expect(() => BackupCodec.decode('[1, 2]'), rejectsWith(BackupError.unreadable));
    });

    test('rejects JSON from another app', () {
      expect(() => BackupCodec.decode('{"name": "x"}'), rejectsWith(BackupError.foreign));
    });

    test('rejects a newer schema', () {
      final root = json()..['schema'] = BackupCodec.schema + 1;
      expect(() => BackupCodec.decode(jsonEncode(root)), rejectsWith(BackupError.tooNew));
    });

    test('rejects missing metadata', () {
      for (final field in ['schema', 'appVersion', 'createdAt', 'data']) {
        final root = json()..remove(field);
        expect(() => BackupCodec.decode(jsonEncode(root)), rejectsWith(BackupError.corrupted), reason: field);
      }
    });

    test('rejects entries whose value does not match their type', () {
      for (final bad in [
        {'type': 'int', 'value': 'seven'},
        {'type': 'bool', 'value': 1},
        {'type': 'stringList', 'value': [1, 2]},
        {'type': 'blob', 'value': 'x'},
        'raw',
      ]) {
        final root = json();
        (root['data'] as Map)['progress.lastVolume'] = bad;
        expect(() => BackupCodec.decode(jsonEncode(root)), rejectsWith(BackupError.corrupted), reason: '$bad');
      }
    });
  });
}
