import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../settings/settings_controller.dart';
import '../display_strings.dart';

/// Toggle + from/to times for switching to the dark theme automatically at night.
class NightScheduleCard extends StatelessWidget {
  const NightScheduleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final schedule = settings.nightSchedule;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SwitchListTile(
            value: schedule.enabled,
            onChanged: (on) => settings.setNightSchedule(schedule.copyWith(enabled: on)),
            secondary: const Icon(Icons.nights_stay_rounded),
            title: const Text(DisplayStrings.nightSchedule),
            subtitle: Text(
              settings.isNightScheduleActive ? DisplayStrings.nightScheduleActive : DisplayStrings.nightScheduleHint,
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: schedule.enabled
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: _TimeButton(
                            label: DisplayStrings.from,
                            minutes: schedule.start,
                            icon: Icons.bedtime_rounded,
                            onPicked: (m) => settings.setNightSchedule(schedule.copyWith(start: m)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TimeButton(
                            label: DisplayStrings.to,
                            minutes: schedule.end,
                            icon: Icons.wb_twilight_rounded,
                            onPicked: (m) => settings.setNightSchedule(schedule.copyWith(end: m)),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Shows a time of day (minutes since midnight) and opens the time picker on tap.
class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.label, required this.minutes, required this.icon, required this.onPicked});

  final String label;
  final int minutes;
  final IconData icon;
  final ValueChanged<int> onPicked;

  TimeOfDay get _time => TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(context: context, initialTime: _time, helpText: label);
    if (picked != null) onPicked(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: () => _pick(context),
      icon: Icon(icon, size: 18),
      label: Text('$label  ${localizations.formatTimeOfDay(_time)}'),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
