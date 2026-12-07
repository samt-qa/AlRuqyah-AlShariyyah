/// Release metadata and public links of the app, in one place.
abstract final class AppInfo {
  /// Must match `version:` in pubspec.yaml (guarded by test/support/app_info_test.dart).
  static const version = '1.0.0';

  static const developer = 'Samt Software Solutions';
  static const contactEmail = 'info@samt.qa';

  static final website = Uri.parse('https://samt.qa');
  static final donate = Uri.parse('https://paypal.me/SamtSoftware');
  static final sourceCode = Uri.parse('https://github.com/samt-qa/AlRuqyah-AlShariyyah');
  static final issues = Uri.parse('https://github.com/samt-qa/AlRuqyah-AlShariyyah/issues');
  static final latestRelease = Uri.parse('https://github.com/samt-qa/AlRuqyah-AlShariyyah/releases/latest');
  static final contactMail = Uri(scheme: 'mailto', path: contactEmail);
}
