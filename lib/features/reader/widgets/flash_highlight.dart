import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';

/// Briefly glows a gold outline around [child] so the user spots the item they jumped to.
class FlashHighlight extends StatefulWidget {
  const FlashHighlight({super.key, required this.child});

  final Widget child;

  @override
  State<FlashHighlight> createState() => _FlashHighlightState();
}

class _FlashHighlightState extends State<FlashHighlight> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
    ..forward(from: 0);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gold = context.palette.gold;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        // Two soft pulses, then fade out.
        final t = _controller.value;
        final strength = (1 - t) * (0.5 + 0.5 * (1 - (2 * ((t * 2) % 1) - 1).abs()));
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: gold.withValues(alpha: strength), width: 3),
            boxShadow: [BoxShadow(color: gold.withValues(alpha: strength * 0.35), blurRadius: 18)],
          ),
          child: child,
        );
      },
    );
  }
}
