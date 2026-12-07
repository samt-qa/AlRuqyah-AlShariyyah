import 'package:material_ui/material_ui.dart';

import 'content_width.dart';

/// Scaffold of a settings sub-page: an app bar with [title] over a centered, scrollable column.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  /// Route that opens a settings sub-page.
  static Route<void> route(Widget page) => MaterialPageRoute<void>(builder: (_) => page);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: ContentWidth.padding(context, top: 8, bottom: 32),
        children: children,
      ),
    );
  }
}

/// Entry of the main settings list: tinted icon, title, current value and a chevron.
class SettingsNavTile extends StatelessWidget {
  const SettingsNavTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Sub-page pushed on tap.
  final Widget page;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 22, color: scheme.onPrimaryContainer),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: () => Navigator.of(context).push(SettingsPage.route(page)),
    );
  }
}
