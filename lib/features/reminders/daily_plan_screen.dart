import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/catalog.dart';
import '../../data/repositories/content_repository.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/future_view.dart';
import '../../shared/widgets/progress_ring.dart';
import '../../shared/widgets/section_header.dart';
import '../progress/progress_controller.dart';
import '../streaks/streaks_controller.dart';
import '../streaks/streaks_strings.dart';
import '../streaks/widgets/streak_summary.dart';
import 'reminder_launch_handler.dart';
import 'reminders_controller.dart';
import 'reminders_strings.dart';
import 'widgets/reminders_section.dart';

/// «خطتي اليومية»: the commitment log, today's wird (volumes of the enabled reminders with what was
/// read today) and the reminder settings.
class DailyPlanScreen extends StatefulWidget {
  const DailyPlanScreen({super.key});

  @override
  State<DailyPlanScreen> createState() => _DailyPlanScreenState();
}

class _DailyPlanScreenState extends State<DailyPlanScreen> {
  late final Future<Catalog> _catalog = context.read<ContentRepository>().catalog();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(RemindersStrings.dailyPlan)),
      body: FutureView<Catalog>(
        future: _catalog,
        builder: (context, catalog) => ListView(
          padding: ContentWidth.padding(context, bottom: 32),
          children: [
            const SectionHeader(title: StreaksStrings.title, icon: Icons.event_available_rounded),
            const StreakSummary(),
            const SectionHeader(title: RemindersStrings.todayPlan, icon: Icons.event_note_rounded),
            _TodayPlan(catalog: catalog),
            const RemindersSection(),
          ],
        ),
      ),
    );
  }
}

class _TodayPlan extends StatelessWidget {
  const _TodayPlan({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    // One row per volume, listing every enabled reminder that opens it, in time order.
    final byVolume = <VolumeSummary, List<Reminder>>{};
    for (final reminder in context.watch<RemindersController>().active) {
      final volume = catalog.volumeById(reminder.volumeId);
      if (volume != null) (byVolume[volume] ??= []).add(reminder);
    }

    if (byVolume.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(RemindersStrings.planEmpty, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, MapEntry(key: volume, value: reminders)) in byVolume.entries.indexed) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            _PlanTile(volume: volume, reminders: reminders),
          ],
        ],
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.volume, required this.reminders});

  final VolumeSummary volume;
  final List<Reminder> reminders;

  @override
  Widget build(BuildContext context) {
    final readToday = context.select<StreaksController, int>((s) => s.readTodayIn(volume.id));
    final hasMarks = context.select<ProgressController, bool>((p) => p.readCount(volume.id) > 0);
    final schedule = reminders.map((r) => '${r.title} ${formatReminderTime(context, r)}').join(' · ');

    return ListTile(
      onTap: () => pushReader(context, volume),
      leading: ProgressRing(done: readToday, total: volume.totalItems),
      title: Text(volume.title),
      subtitle: Text('$schedule\n${RemindersStrings.readToday}: ${StreaksStrings.items(readToday)}'),
      isThreeLine: true,
      trailing: hasMarks
          ? IconButton(
              tooltip: RemindersStrings.restartWird,
              icon: const Icon(Icons.restart_alt_rounded),
              onPressed: () => _confirmRestart(context),
            )
          : null,
    );
  }

  /// Athkar are repeated daily, so offer to clear yesterday's marks and read the volume afresh.
  Future<void> _confirmRestart(BuildContext context) async {
    final progress = context.read<ProgressController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(RemindersStrings.restartWird),
        content: const Text(RemindersStrings.restartWirdBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(RemindersStrings.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text(RemindersStrings.restart)),
        ],
      ),
    );
    if (confirmed ?? false) progress.resetVolume(volume.id);
  }
}
