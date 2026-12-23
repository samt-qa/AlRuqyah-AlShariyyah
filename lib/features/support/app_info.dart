import 'package:flutter/foundation.dart';

/// Release metadata and public links of the app, in one place.
abstract final class AppInfo {
  /// Must match `version:` in pubspec.yaml (guarded by test/support/app_info_test.dart).
  static const version = '1.1.0';

  static const developer = 'Samt Software Solutions';
  static const contactEmail = 'info@samt.qa';

  static final website = Uri.parse('https://samt.qa');
  static final donate = Uri.parse('https://paypal.me/SamtSoftware');
  static final sourceCode = Uri.parse('https://github.com/samt-qa/AlRuqyah-AlShariyyah');
  static final issues = Uri.parse('https://github.com/samt-qa/AlRuqyah-AlShariyyah/issues');
  static final latestRelease = Uri.parse('https://github.com/samt-qa/AlRuqyah-AlShariyyah/releases/latest');
  static final projectSite = Uri.parse('https://samt-qa.github.io/AlRuqyah-AlShariyyah/');

  static bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// App Store guideline 3.1.1 forbids external donation links to the developer, so iOS hides PayPal.
  static bool get showDonate => !_isIOS;

  /// Link sent by «مشاركة التطبيق»: the APK release on Android, the project site on iOS.
  static Uri get shareLink => _isIOS ? projectSite : latestRelease;

  static final contactMail = Uri(scheme: 'mailto', path: contactEmail);
}
