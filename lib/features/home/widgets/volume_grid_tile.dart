import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../../data/models/catalog.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../favorites/favorite_actions.dart';
import '../../progress/progress_controller.dart';

/// Square tile for the grid layout of the home screen.
class VolumeGridTile extends StatelessWidget {
  const VolumeGridTile({super.key, required this.volume, required this.icon, required this.onTap});

  final VolumeSummary volume;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = context.select<ProgressController, int>((p) => p.readCount(volume.id));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: () => toggleVolumeFavorite(context, volume.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(width: 6),
                  FavoriteBadge(volumeId: volume.id, size: 20),
                  const Spacer(),
                  ProgressRing(done: done, total: volume.totalItems, size: 36),
                ],
              ),
              const Spacer(),
              Text(
                volume.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.35),
              ),
              const SizedBox(height: 4),
              Text(
                '${volume.ayatCount.toArabicDigits} ${AppStrings.ayah}',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
