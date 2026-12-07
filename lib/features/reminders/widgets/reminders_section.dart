import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/models/catalog.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/future_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../reminders_controller.dart';
import '../reminders_strings.dart';

/// Localized clock time of [reminder], e.g. «٦:٠٠ ص».
String formatReminderTime(BuildContext context, Reminder reminder) => MaterialLocalizations.of(context)
    .formatTimeOfDay(TimeOfDay(hour: reminder.hour, minute: reminder.minute));

/// «التذكيرات»: toggle, retime, add and delete daily reminders. Used in settings and the plan screen.
class RemindersSection extends StatelessWidget {
  const RemindersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = context.watch<RemindersController>().reminders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: RemindersStrings.reminders,
          icon: Icons.notifications_none_rounded,
          trailing: TextButton.icon(
            onPressed: () => _addCustom(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text(RemindersStrings.addReminder),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, reminder) in reminders.indexed) ...[
                if (i > 0) const Divider(indent: 16, endIndent: 16),
                _ReminderTile(reminder: reminder),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addCustom(BuildContext context) async {
    final controller = context.read<RemindersController>();
    final volume = await showModalBottomSheet<VolumeSummary>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _VolumePicker(),
    );
    if (volume == null || !context.mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 8, minute: 0));
    if (time == null || !context.mounted) return;
    final allowed = await controller.addCustom(
      volumeId: volume.id,
      title: volume.title,
      hour: time.hour,
      minute: time.minute,
    );
    if (context.mounted) _confirm(context, allowed: allowed);
  }
}

/// Tells the user whether turning a reminder on worked.
void _confirm(BuildContext context, {required bool allowed}) => allowed
    ? AppToast.show(context, RemindersStrings.reminderOn, icon: Icons.notifications_active_rounded)
    : AppToast.show(context, RemindersStrings.permissionDenied, icon: Icons.notifications_off_rounded);

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder});

  final Reminder reminder;

  static const _presetIcons = {
    1: Icons.wb_sunny_outlined,
    2: Icons.wb_twilight_rounded,
    3: Icons.bedtime_outlined,
    4: Icons.auto_stories_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final controller = context.read<RemindersController>();
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: () => _pickTime(context, controller),
      leading: Icon(
        _presetIcons[reminder.id] ?? Icons.notifications_none_rounded,
        color: reminder.enabled ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(reminder.title),
      subtitle: Row(
        children: [
          Text(formatReminderTime(context, reminder)),
          const SizedBox(width: 4),
          Icon(Icons.edit_outlined, size: 14, color: scheme.onSurfaceVariant),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!reminder.isPreset)
            IconButton(
              tooltip: RemindersStrings.deleteReminder,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () {
                controller.remove(reminder);
                AppToast.show(context, RemindersStrings.reminderDeleted, icon: Icons.delete_outline_rounded);
              },
            ),
          Switch(
            value: reminder.enabled,
            onChanged: (on) async {
              final allowed = await controller.setEnabled(reminder, on);
              if (on && context.mounted) _confirm(context, allowed: allowed);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, RemindersController controller) async {
    final time = await showTimePicker(
      context: context,
      helpText: RemindersStrings.changeTime,
      initialTime: TimeOfDay(hour: reminder.hour, minute: reminder.minute),
    );
    if (time != null) controller.setTime(reminder, hour: time.hour, minute: time.minute);
  }
}

/// Bottom sheet listing every volume to attach a custom reminder to.
class _VolumePicker extends StatelessWidget {
  const _VolumePicker();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: FutureView<Catalog>(
        future: context.read<ContentRepository>().catalog(),
        builder: (context, catalog) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                RemindersStrings.chooseVolume,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            for (final group in catalog.groups)
              for (final volume in group.volumes)
                ListTile(
                  title: Text(volume.title),
                  onTap: () => Navigator.of(context).pop(volume),
                ),
          ],
        ),
      ),
    );
  }
}
