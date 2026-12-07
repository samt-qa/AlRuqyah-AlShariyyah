import 'package:material_ui/material_ui.dart';

import 'section_header.dart';

/// A settings block: an optional [SectionHeader] over a card of tiles separated by thin dividers.
/// Without a [title] (e.g. when the page's app bar already names it) only a small gap precedes the card.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, this.title, this.icon, this.trailing, required this.tiles});

  final String? title;
  final IconData? icon;
  final Widget? trailing;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          SectionHeader(title: title, icon: icon, trailing: trailing)
        else
          const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, tile) in tiles.indexed) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                tile,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
