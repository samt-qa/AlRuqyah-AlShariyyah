import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../../data/models/item_key.dart';
import '../athkar_counter_strings.dart';
import '../repeat_counter_controller.dart';

/// Shows [child] (a dhikr) with a compact «٠ / ٣» counter under it.
/// Use [RepeatCounter.wrap] so athkar said once stay exactly as they are.
class RepeatCounter extends StatelessWidget {
  const RepeatCounter({super.key, required this.itemKey, required this.target, required this.child});

  static Widget wrap({required ItemKey itemKey, required int target, required Widget child}) =>
      target > 1 ? RepeatCounter(itemKey: itemKey, target: target, child: child) : child;

  final ItemKey itemKey;
  final int target;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        const SizedBox(height: 10),
        Align(alignment: AlignmentDirectional.centerEnd, child: _CounterPill(itemKey: itemKey, target: target)),
      ],
    );
  }
}

class _CounterPill extends StatelessWidget {
  const _CounterPill({required this.itemKey, required this.target});

  final ItemKey itemKey;
  final int target;

  @override
  Widget build(BuildContext context) {
    final count = context.select<RepeatCounterController, int>((c) => c.count(itemKey));
    final palette = context.palette;
    final theme = Theme.of(context);
    final done = count >= target;
    final accent = done ? palette.readAccent : palette.gold;

    return Semantics(
      label: AthkarCounterStrings.progress(count.toArabicDigits, target.toArabicDigits),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsetsDirectional.fromSTEB(10, 4, count > 0 ? 2 : 12, 4),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                value: count / target,
                strokeWidth: 2.5,
                color: accent,
                backgroundColor: accent.withValues(alpha: 0.2),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
              child: Text(
                '${count.toArabicDigits} / ${target.toArabicDigits}',
                key: ValueKey(count),
                style: theme.textTheme.labelLarge?.copyWith(color: accent, fontWeight: FontWeight.w700),
              ),
            ),
            if (count > 0)
              IconButton(
                tooltip: AthkarCounterStrings.resetCounter,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(width: 32, height: 28),
                padding: EdgeInsets.zero,
                iconSize: 18,
                color: accent,
                icon: const Icon(Icons.restart_alt_rounded),
                onPressed: () => context.read<RepeatCounterController>().reset(itemKey),
              ),
          ],
        ),
      ),
    );
  }
}
