import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_palette.dart';
import '../../core/utils/arabic_numbers.dart';

/// Circular read-progress indicator with the percentage (or a check when complete) inside.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.done, required this.total, this.size = 44});

  final int done;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final value = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final complete = value >= 1;

    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: v,
              strokeWidth: 3.5,
              strokeCap: StrokeCap.round,
              color: palette.readAccent,
              backgroundColor: palette.cardBorder,
            ),
            Center(
              child: complete
                  ? Icon(Icons.check_rounded, color: palette.readAccent, size: size * 0.5)
                  : Text(
                      '${(v * 100).round().toArabicDigits}٪',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(fontSize: size * 0.24, fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
