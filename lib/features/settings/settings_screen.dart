import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/arabic_numbers.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/settings_group.dart';
import '../../shared/widgets/settings_page.dart';
import '../audio/audio_strings.dart';
import '../audio/recitation_controller.dart';
import '../audio/widgets/audio_settings_section.dart';
import '../backup/backup_section.dart';
import '../backup/backup_strings.dart';
import '../display/widgets/reader_typography_controls.dart';
import '../faq/faq_entry_tile.dart';
import '../reminders/reminders_controller.dart';
import '../reminders/reminders_strings.dart';
import '../reminders/widgets/reminders_section.dart';
import '../support/app_info.dart';
import '../support/support_section.dart';
import '../support/support_strings.dart';
import '../tafsir/ayah_texts.dart';
import '../tafsir/meanings_controller.dart';
import '../tafsir/meanings_widgets.dart';
import '../tafsir/tafsir_strings.dart';
import 'appearance_settings_page.dart';
import 'settings_controller.dart';

/// Short list of categories, each opening its own page, with the theme as a quick control on top.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final language = context.select<MeaningsController, MeaningsLanguage>((m) => m.language);
    final reciter = context.select<RecitationController, String>((c) => c.reciter.name);
    final activeReminders = context.select<RemindersController, int>((r) => r.active.length);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: ListView(
        padding: ContentWidth.padding(context, bottom: 32),
        children: [
          const SectionHeader(title: AppStrings.appearance),
          const AppearancePicker(),
          SettingsGroup(
            title: AppStrings.personalize,
            tiles: [
              SettingsNavTile(
                icon: Icons.format_size_rounded,
                title: AppStrings.appearanceAndFont,
                subtitle: '${appearanceLabels[settings.appearance]} · '
                    '${ReaderTypographyControls.fontLabels[settings.quranFont]}',
                page: const AppearanceSettingsPage(),
              ),
              SettingsNavTile(
                icon: Icons.chrome_reader_mode_outlined,
                title: AppStrings.reading,
                subtitle: language.isEnabled ? '${TafsirStrings.meanings}: ${language.label}' : AppStrings.readingHint,
                page: const _ReadingSettingsPage(),
              ),
              SettingsNavTile(
                icon: Icons.headphones_rounded,
                title: AudioStrings.sectionTitle,
                subtitle: '${AudioStrings.reciter}: $reciter',
                page: const SettingsPage(title: AudioStrings.sectionTitle, children: [AudioSettingsSection()]),
              ),
              SettingsNavTile(
                icon: Icons.notifications_none_rounded,
                title: RemindersStrings.reminders,
                subtitle: activeReminders > 0
                    ? AppStrings.remindersOn(activeReminders.toArabicDigits)
                    : AppStrings.remindersOff,
                page: const SettingsPage(title: RemindersStrings.reminders, children: [RemindersSection(showTitle: false)]),
              ),
            ],
          ),
          SettingsGroup(
            title: AppStrings.appSection,
            tiles: [
              const SettingsNavTile(
                icon: Icons.settings_backup_restore_rounded,
                title: BackupStrings.section,
                subtitle: AppStrings.backupHint,
                page: SettingsPage(title: BackupStrings.section, children: [BackupSettingsSection()]),
              ),
              SettingsNavTile(
                icon: Icons.info_outline_rounded,
                title: SupportStrings.section,
                subtitle: '${AppInfo.showDonate ? '${SupportStrings.donate} · ' : ''}'
                    '${SupportStrings.version} ${AppInfo.version}',
                page: const SettingsPage(
                  title: SupportStrings.section,
                  children: [SizedBox(height: 12), FaqEntryTile(), SupportSettingsSection()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// «القراءة»: haptic feedback when marking read, and the translation of meanings.
class _ReadingSettingsPage extends StatelessWidget {
  const _ReadingSettingsPage();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    return SettingsPage(
      title: AppStrings.reading,
      children: [
        SettingsGroup(
          tiles: [
            SwitchListTile(
              value: settings.haptics,
              onChanged: settings.setHaptics,
              secondary: const Icon(Icons.vibration_rounded),
              title: const Text(AppStrings.haptics),
              subtitle: const Text(AppStrings.tapToMarkHint),
            ),
          ],
        ),
        const MeaningsSettingsSection(),
      ],
    );
  }
}
