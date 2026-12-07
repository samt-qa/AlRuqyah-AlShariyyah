import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The app's single notification style: a compact rounded pill near the bottom, in the theme's
/// colours, with an icon, the message and an optional «تراجع». It slides in, then leaves on its own.
/// Only one toast is visible at a time; a new one replaces the current one.
abstract final class AppToast {
  static OverlayEntry? _entry;
  static Timer? _timer;
  static final _hide = ValueNotifier(false);

  static const _visibleFor = Duration(milliseconds: 2600);
  static const _animation = Duration(milliseconds: 260);

  static void show(
    BuildContext context,
    String message, {
    IconData icon = Icons.check_circle_rounded,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _removeNow();
    final overlay = Overlay.of(context, rootOverlay: true);
    _hide.value = false;
    _entry = OverlayEntry(
      builder: (_) => _ToastView(
        message: message,
        icon: icon,
        actionLabel: actionLabel,
        hide: _hide,
        onAction: onAction == null
            ? null
            : () {
                onAction();
                dismiss();
              },
      ),
    );
    overlay.insert(_entry!);
    _timer = Timer(_visibleFor, dismiss);
  }

  /// Animates the current toast out.
  static void dismiss() {
    _timer?.cancel();
    if (_entry == null) return;
    _hide.value = true;
    final entry = _entry;
    Timer(_animation, () {
      if (identical(entry, _entry)) _removeNow();
    });
  }

  static void _removeNow() {
    _timer?.cancel();
    _entry?.remove();
    _entry = null;
  }
}

class _ToastView extends StatelessWidget {
  const _ToastView({
    required this.message,
    required this.icon,
    required this.hide,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final ValueListenable<bool> hide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 96;

    return Positioned(
      left: 24,
      right: 24,
      bottom: bottom,
      child: Center(
        child: ValueListenableBuilder<bool>(
          valueListenable: hide,
          builder: (context, hidden, child) => TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: hidden ? 0 : 1),
            duration: AppToast._animation,
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
            ),
            child: child,
          ),
          child: Material(
            color: scheme.inverseSurface,
            elevation: 6,
            shadowColor: Colors.black38,
            shape: const StadiumBorder(),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16, 10, onAction == null ? 20 : 8, 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: scheme.inversePrimary),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onInverseSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (onAction != null && actionLabel != null) ...[
                    const SizedBox(width: 6),
                    TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.inversePrimary,
                        visualDensity: VisualDensity.compact,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(actionLabel!, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
