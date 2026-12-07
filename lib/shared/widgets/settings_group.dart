import 'package:material_ui/material_ui.dart';

import 'section_header.dart';

/// A titled settings block: a [SectionHeader] over a card of tiles separated by thin dividers.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.icon, required this.tiles});

  final String title;
  final IconData icon;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title, icon: icon),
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
