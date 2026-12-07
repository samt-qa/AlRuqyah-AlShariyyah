import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Keeps content at a comfortable reading width on tablets.
///
/// Phones are unaffected (their width is below [max]); on wider screens the side padding grows so
/// the content stays centered while the whole screen still scrolls.
abstract final class ContentWidth {
  /// Widest a column of text or cards is allowed to be.
  static const double max = 720;

  /// Widest a modal bottom sheet is allowed to be (applied through the theme).
  static const double sheet = 640;

  /// Padding for a full-width scrollable body (ListView, SingleChildScrollView…): at least
  /// [horizontal] on each side, widened so the content never exceeds [max].
  static EdgeInsets padding(BuildContext context, {double horizontal = 16, double top = 0, double bottom = 0}) {
    final side = math.max(horizontal, (MediaQuery.sizeOf(context).width - max) / 2);
    return EdgeInsets.fromLTRB(side, top, side, bottom);
  }
}
