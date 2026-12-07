import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/arabic_numbers.dart';
import '../auto_scroll_settings.dart';
import '../focus_mode_controller.dart';
import '../focus_strings.dart';

/// Small floating pill shown in focus mode: exit, slower, play / pause, faster.
class FocusControls extends StatelessWidget {
  const FocusControls({super.key, required this.controller});

  final FocusModeController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = context.watch<AutoScrollSettings>();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Material(
        color: scheme.surfaceContainerHigh.withValues(alpha: 0.94),
        elevation: 4,
        shadowColor: Colors.black26,
        shape: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: FocusStrings.exit,
                icon: const Icon(Icons.close_rounded),
                onPressed: controller.exit,
              ),
              IconButton(
                tooltip: FocusStrings.slower,
                icon: const Icon(Icons.remove_rounded),
                onPressed: settings.canSlowDown ? settings.slower : null,
              ),
              IconButton.filled(
                tooltip: controller.playing ? FocusStrings.pause : FocusStrings.play,
                icon: Icon(controller.playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                onPressed: controller.togglePlaying,
              ),
              IconButton(
                tooltip: FocusStrings.faster,
                icon: const Icon(Icons.add_rounded),
                onPressed: settings.canSpeedUp ? settings.faster : null,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 2, end: 10),
                child: Text(
                  FocusStrings.speed((settings.level + 1).toArabicDigits),
                  style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
