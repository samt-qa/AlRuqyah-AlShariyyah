import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruqya/features/support/app_info.dart';

void main() {
  test('AppInfo.version matches pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    final version = line.substring('version:'.length).trim().split('+').first;
    expect(AppInfo.version, version);
  });

  test('iOS hides the external donation link and shares no APK link', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(AppInfo.showDonate, isFalse);
    expect(AppInfo.shareLink, AppInfo.projectSite);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(AppInfo.showDonate, isTrue);
    expect(AppInfo.shareLink, AppInfo.latestRelease);
  });
}
