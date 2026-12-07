import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_palette.dart';
import '../../progress/progress_controller.dart';

/// A tappable card that reflects the read state of [itemKey].
/// Used by both Quran passages and athkar so the marking behaviour lives in one place.
class ReadableCard extends StatefulWidget {
  const ReadableCard({
    super.key,
    required this.itemKey,
    required this.onToggle,
    required this.child,
    this.onLongPress,
  });

  final ItemKey itemKey;
  final ValueChanged<ItemKey> onToggle;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  State<ReadableCard> createState() => _ReadableCardState();
}

class _ReadableCardState extends State<ReadableCard> {
  static const _badgeSize = 26.0;
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isRead = context.select<ProgressController, bool>((p) => p.isRead(widget.itemKey));

    return Semantics(
      checked: isRead,
      button: true,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        child: GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapCancel: () => _setPressed(false),
          onTapUp: (_) => _setPressed(false),
          onTap: () => widget.onToggle(widget.itemKey),
          onLongPress: widget.onLongPress,
          // The badge sits on the card's corner, outside the text area, so it is never clipped
          // and never covers the words.
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                decoration: BoxDecoration(
                  color: isRead ? palette.readSurface : palette.readerSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isRead ? palette.readAccent : palette.cardBorder,
                    width: isRead ? 1.5 : 1,
                  ),
                ),
                child: widget.child,
              ),
              PositionedDirectional(
                top: -_badgeSize / 3,
                end: -_badgeSize / 4,
                child: AnimatedScale(
                  scale: isRead ? 1 : 0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: _badgeSize,
                    height: _badgeSize,
                    decoration: BoxDecoration(
                      color: palette.readAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2.5),
                    ),
                    child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
