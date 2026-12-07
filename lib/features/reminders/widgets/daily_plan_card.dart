import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../streaks/streaks_controller.dart';
import '../../streaks/streaks_strings.dart';
import '../daily_plan_screen.dart';
import '../reminders_strings.dart';

/// Compact home entry to «خطتي اليومية» with today's reading and the current streak.
class DailyPlanCard extends StatelessWidget {
  const DailyPlanCard({super.key});

  @override
  Widget build(BuildContext context) {
    final streaks = context.watch<StreaksController>();
    final scheme = Theme.of(context).colorScheme;
    final today = streaks.todayCount;
    final streak = streaks.currentStreak;
    final subtitle = [
      today > 0 ? '${RemindersStrings.readToday} ${StreaksStrings.items(today)}' : RemindersStrings.startToday,
      if (streak > 0) '${StreaksStrings.currentStreak}: ${StreaksStrings.days(streak)}',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DailyPlanScreen())),
          leading: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            child: Icon(Icons.event_note_rounded, color: scheme.onPrimaryContainer),
          ),
          title: const Text(RemindersStrings.dailyPlan),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_left_rounded),
        ),
      ),
    );
  }
}
