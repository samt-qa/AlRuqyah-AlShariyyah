import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_palette.dart';
import '../../shared/widgets/content_width.dart';
import 'app_info.dart';
import 'external_link.dart';
import 'support_strings.dart';

/// Concise Arabic privacy policy (the full bilingual text lives in store/PRIVACY.md).
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge?.copyWith(height: 1.8);

    return Scaffold(
      appBar: AppBar(title: const Text(SupportStrings.privacy)),
      body: ListView(
        padding: ContentWidth.padding(context, top: 8, bottom: 32),
        children: [
          Text(SupportStrings.privacyIntro, style: body?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final point in SupportStrings.privacyPoints)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle_rounded, size: 20, color: context.palette.gold),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(point.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(point.body, style: body),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(SupportStrings.privacyContact, style: body),
              TextButton(
                onPressed: () => openExternalLink(context, AppInfo.contactMail),
                child: const Text(AppInfo.contactEmail, textDirection: TextDirection.ltr),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
