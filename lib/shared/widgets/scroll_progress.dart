import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_palette.dart';

/// Thin soft-red bar under the app bar that fills as the user scrolls toward the end.
class ScrollProgressBar extends StatelessWidget implements PreferredSizeWidget {
  const ScrollProgressBar({super.key, required this.controller});

  final ScrollController controller;

  static const _height = 4.0;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final color = context.palette.scrollProgress;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        var value = 0.0;
        if (controller.hasClients && controller.position.hasContentDimensions) {
          final max = controller.position.maxScrollExtent;
          value = max <= 0 ? 1 : (controller.offset / max).clamp(0.0, 1.0);
        }
        return LinearProgressIndicator(
          value: value,
          minHeight: _height,
          color: color,
          backgroundColor: color.withValues(alpha: 0.15),
        );
      },
    );
  }
}

/// Floating button that appears after scrolling down and smoothly returns to the top.
class BackToTopButton extends StatelessWidget {
  const BackToTopButton({super.key, required this.controller, required this.tooltip});

  final ScrollController controller;
  final String tooltip;

  static const _threshold = 600.0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final visible = controller.hasClients && controller.offset > _threshold;
        return AnimatedScale(
          scale: visible ? 1 : 0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: FloatingActionButton.small(
            tooltip: tooltip,
            heroTag: null,
            onPressed: visible
                ? () => controller.animateTo(0, duration: const Duration(milliseconds: 600), curve: Curves.easeOutCubic)
                : null,
            child: const Icon(Icons.keyboard_arrow_up_rounded, size: 28),
          ),
        );
      },
    );
  }
}
