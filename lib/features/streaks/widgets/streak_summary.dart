import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_palette.dart';
import '../streaks_controller.dart';
import '../streaks_strings.dart';

/// Current and longest streak with a quiet seven-day row of dots.
class StreakSummary extends StatelessWidget {
  const StreakSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final streaks = context.watch<StreaksController>();
    final theme = Theme.of(context);
    final current = streaks.currentStreak;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _Stat(icon: Icons.event_repeat_rounded, label: StreaksStrings.currentStreak, value: current),
                ),
                Expanded(
                  child: _Stat(
                    icon: Icons.landscape_outlined,
                    label: StreaksStrings.longestStreak,
                    value: streaks.longestStreak,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(StreaksStrings.lastWeek, style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            WeekDots(days: streaks.week, isActive: streaks.isActive, today: streaks.today),
            const SizedBox(height: 14),
            Text(
              current == 0 ? StreaksStrings.noActivityYet : StreaksStrings.keepGoing,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: context.palette.gold),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              Text(
                StreaksStrings.days(value),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Seven small circles, filled on days with reading; today is outlined in gold.
class WeekDots extends StatelessWidget {
  const WeekDots({super.key, required this.days, required this.isActive, required this.today, this.size = 28});

  final List<DayKey> days;
  final bool Function(DayKey day) isActive;
  final DayKey today;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textStyle = Theme.of(context).textTheme.labelSmall;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final day in days)
          Builder(
            builder: (context) {
              final active = isActive(day);
              return Semantics(
                label: active ? StreaksStrings.activeDay : StreaksStrings.inactiveDay,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? palette.readSurface : null,
                        border: Border.all(
                          color: day == today ? palette.gold : (active ? palette.readAccent : palette.cardBorder),
                          width: day == today ? 1.8 : 1.2,
                        ),
                      ),
                      child: active ? Icon(Icons.check_rounded, size: size * 0.55, color: palette.readAccent) : null,
                    ),
                    const SizedBox(height: 4),
                    Text(StreaksStrings.weekdayLetter(day.weekday), style: textStyle),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
