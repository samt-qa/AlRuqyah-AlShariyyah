import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../../data/models/catalog.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../favorites/favorite_actions.dart';
import '../../progress/progress_controller.dart';

class VolumeTile extends StatelessWidget {
  const VolumeTile({super.key, required this.volume, required this.onTap});

  final VolumeSummary volume;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = context.select<ProgressController, int>((p) => p.readCount(volume.id));

    return InkWell(
      onTap: onTap,
      onLongPress: () => toggleVolumeFavorite(context, volume.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(volume.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    '${volume.ayatCount.toArabicDigits} ${AppStrings.ayah} • '
                    '${volume.athkarCount.toArabicDigits} ${AppStrings.athkar}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FavoriteBadge(volumeId: volume.id),
            const SizedBox(width: 8),
            ProgressRing(done: done, total: volume.totalItems),
          ],
        ),
      ),
    );
  }
}
