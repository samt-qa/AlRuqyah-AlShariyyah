import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/features/support/app_info.dart';

void main() {
  test('AppInfo.version matches pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    final version = line.substring('version:'.length).trim().split('+').first;
    expect(AppInfo.version, version);
  });
}
