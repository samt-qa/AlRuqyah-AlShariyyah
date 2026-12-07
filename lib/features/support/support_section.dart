import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_palette.dart';
import '../../shared/widgets/settings_group.dart';
import 'app_info.dart';
import 'external_link.dart';
import 'privacy_policy_screen.dart';
import 'support_strings.dart';

/// Settings block «عن التطبيق»: support the developer, share, source code, privacy and version.
class SupportSettingsSection extends StatelessWidget {
  const SupportSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final gold = context.palette.gold;
    return SettingsGroup(
      title: SupportStrings.section,
      icon: Icons.info_outline_rounded,
      tiles: [
        ListTile(
          leading: Icon(Icons.volunteer_activism_rounded, color: gold),
          title: const Text(SupportStrings.donate, style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text(SupportStrings.donateHint),
          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
          onTap: () => openExternalLink(context, AppInfo.donate),
        ),
        ListTile(
          leading: const Icon(Icons.share_rounded),
          title: const Text(SupportStrings.shareApp),
          subtitle: const Text(SupportStrings.shareAppHint),
          onTap: () => _shareApp(context),
        ),
        ListTile(
          leading: const Icon(Icons.code_rounded),
          title: const Text(SupportStrings.sourceCode),
          subtitle: const Text(SupportStrings.sourceCodeHint),
          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
          onTap: () => openExternalLink(context, AppInfo.sourceCode),
        ),
        ListTile(
          leading: const Icon(Icons.feedback_outlined),
          title: const Text(SupportStrings.reportIssue),
          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
          onTap: () => openExternalLink(context, AppInfo.issues),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text(SupportStrings.privacy),
          subtitle: const Text(SupportStrings.privacyHint),
          trailing: const Icon(Icons.chevron_left_rounded),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyScreen()),
          ),
        ),
        const ListTile(
          leading: Icon(Icons.new_releases_outlined),
          title: Text(SupportStrings.version),
          trailing: Text(AppInfo.version, textDirection: TextDirection.ltr),
        ),
      ],
    );
  }

  static Future<void> _shareApp(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    return SharePlus.instance.share(
      ShareParams(
        text: '${SupportStrings.shareMessage}\n${AppInfo.latestRelease}',
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}
