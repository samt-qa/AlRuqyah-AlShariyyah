import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../data/models/catalog.dart';
import '../../progress/progress_controller.dart';
import '../../reminders/widgets/daily_plan_tile.dart';

/// One compact card at the top of home: «تابع القراءة» (once a volume was opened) and «خطتي اليومية».
class HomeShortcutsCard extends StatelessWidget {
  const HomeShortcutsCard({super.key, required this.catalog, required this.onOpen});

  final Catalog catalog;
  final ValueChanged<VolumeSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    final lastId = context.select<ProgressController, int?>((p) => p.lastVolumeId);
    final last = lastId == null ? null : catalog.volumeById(lastId);
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (last != null) ...[
            ListTile(
              onTap: () => onOpen(last),
              leading: CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                child: Icon(Icons.bookmark_rounded, color: scheme.onSecondaryContainer),
              ),
              title: const Text(AppStrings.continueReading),
              subtitle: Text(last.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_left_rounded),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
          ],
          const DailyPlanTile(),
        ],
      ),
    );
  }
}
