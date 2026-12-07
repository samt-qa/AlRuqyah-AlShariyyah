import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/arabic_numbers.dart';
import '../../core/utils/reader_text.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/settings_page.dart';
import '../display/widgets/night_schedule_card.dart';
import '../display/widgets/reader_typography_controls.dart';
import 'settings_controller.dart';

/// Label of each appearance mode, shared by the picker and the settings summary.
const appearanceLabels = {
  AppearanceMode.system: AppStrings.themeSystem,
  AppearanceMode.light: AppStrings.themeLight,
  AppearanceMode.dark: AppStrings.themeDark,
  AppearanceMode.reading: AppStrings.themeReading,
};

/// «المظهر والخط»: theme, night schedule, font sizes, Mushaf typeface and line spacing.
class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return SettingsPage(
      title: AppStrings.appearanceAndFont,
      children: [
        const SectionHeader(title: AppStrings.appearance, icon: Icons.palette_outlined),
        const AppearancePicker(),
        const SizedBox(height: 12),
        const NightScheduleCard(),
        SectionHeader(
          title: AppStrings.fontSizes,
          icon: Icons.format_size_rounded,
          trailing: TextButton(onPressed: settings.resetFontSizes, child: const Text(AppStrings.resetDefaults)),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ScaleSlider(
                  label: AppStrings.quranFont,
                  value: settings.readerScale,
                  range: SettingsController.readerScaleRange,
                  onChanged: settings.setReaderScale,
                ),
                const SizedBox(height: 8),
                _ScaleSlider(
                  label: AppStrings.appFont,
                  value: settings.appScale,
                  range: SettingsController.appScaleRange,
                  onChanged: settings.setAppScale,
                ),
                const Divider(height: 24),
                const ReaderTypographyControls(),
                const SizedBox(height: 12),
                const _Preview(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Row of the four appearance modes; also offered as a quick control on the main settings screen.
class AppearancePicker extends StatelessWidget {
  const AppearancePicker({super.key});

  static const _icons = {
    AppearanceMode.system: Icons.brightness_auto_rounded,
    AppearanceMode.light: Icons.light_mode_rounded,
    AppearanceMode.dark: Icons.dark_mode_rounded,
    AppearanceMode.reading: Icons.menu_book_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        for (final (i, mode) in AppearanceMode.values.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _OptionTile(
              icon: _icons[mode]!,
              label: appearanceLabels[mode]!,
              selected: mode == settings.appearance,
              color: color,
              onTap: () => settings.setAppearance(mode),
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.12) : palette.readerSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? color : palette.cardBorder, width: selected ? 1.6 : 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? color : null),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScaleSlider extends StatelessWidget {
  const _ScaleSlider({required this.label, required this.value, required this.range, required this.onChanged});

  final String label;
  final double value;
  final ({double min, double max}) range;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final percent = '${(value * 100).round().toArabicDigits}٪';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyLarge)),
            Text(percent, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.text_decrease_rounded, size: 18),
            Expanded(
              child: Slider(
                value: value,
                min: range.min,
                max: range.max,
                divisions: ((range.max - range.min) / 0.05).round(),
                label: percent,
                onChanged: onChanged,
              ),
            ),
            const Icon(Icons.text_increase_rounded, size: 22),
          ],
        ),
      ],
    );
  }
}

/// Live preview using the generic basmala-free sample to reflect both scales.
class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.preview, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
            style: context.athkarStyle,
            textScaler: context.readerTextScaler,
          ),
        ],
      ),
    );
  }
}
