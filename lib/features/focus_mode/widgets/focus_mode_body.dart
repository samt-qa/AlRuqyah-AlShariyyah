import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auto_scroll_settings.dart';
import '../focus_mode_controller.dart';

/// Wraps the reader content for the focus mode:
/// * scrolls [scroll] smoothly while [controller] is playing, at the speed of [AutoScrollSettings],
///   holding still while a finger is on the screen so the user can drag or tap to mark an item;
/// * pauses at the end of the content;
/// * turns the back gesture into «exit focus mode» while the mode is on;
/// * keeps the text clear of display cutouts once the app bar is gone.
class FocusModeBody extends StatefulWidget {
  const FocusModeBody({super.key, required this.controller, required this.scroll, required this.child});

  final FocusModeController controller;
  final ScrollController scroll;
  final Widget child;

  @override
  State<FocusModeBody> createState() => _FocusModeBodyState();
}

class _FocusModeBodyState extends State<FocusModeBody> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  Duration _last = Duration.zero;
  int _pointers = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_sync);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    _ticker.dispose();
    super.dispose();
  }

  void _sync() {
    if (widget.controller.playing && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!widget.controller.playing && _ticker.isActive) {
      _ticker.stop();
    }
    setState(() {}); // Rebuilds the PopScope / SafeArea for the new mode.
  }

  void _onTick(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = elapsed;
    final scroll = widget.scroll;
    // While touched, the user's own drag or tap takes precedence (jumpTo would cancel a drag).
    if (_pointers > 0 || !scroll.hasClients || !scroll.position.hasContentDimensions) return;

    final position = scroll.position;
    if (position.pixels >= position.maxScrollExtent) {
      widget.controller.pause();
      return;
    }
    final speed = context.read<AutoScrollSettings>().pixelsPerSecond;
    position.jumpTo((position.pixels + speed * seconds).clamp(0.0, position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.controller.active;
    return PopScope(
      canPop: !active,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.controller.exit();
      },
      child: Listener(
        onPointerDown: (_) => _pointers++,
        onPointerUp: (_) => _pointers--,
        onPointerCancel: (_) => _pointers--,
        child: SafeArea(top: active, bottom: false, child: widget.child),
      ),
    );
  }
}
