import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../data/models/catalog.dart';

/// Shortcut to the last volume the user opened.
class ContinueCard extends StatelessWidget {
  const ContinueCard({super.key, required this.volume, required this.onTap});

  final VolumeSummary volume;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          child: Icon(Icons.bookmark_rounded, color: scheme.onSecondaryContainer),
        ),
        title: const Text(AppStrings.continueReading),
        subtitle: Text(volume.title),
        trailing: const Icon(Icons.chevron_left_rounded),
      ),
    );
  }
}
