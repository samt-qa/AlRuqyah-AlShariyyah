import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../shared/widgets/app_toast.dart';
import '../settings/settings_controller.dart';
import 'favorites_controller.dart';

/// Saves / unsaves a whole section with haptic feedback and an undo toast.
/// Used by the home tiles (long press) and the heart in the reader, so both behave the same.
void toggleVolumeFavorite(BuildContext context, int volumeId) {
  final favorites = context.read<FavoritesController>();
  final added = favorites.toggleVolume(volumeId);

  if (context.read<SettingsController>().haptics) {
    added ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick();
  }

  AppToast.show(
    context,
    added ? AppStrings.addedToFavorites : AppStrings.removedFromFavorites,
    icon: added ? Icons.favorite_rounded : Icons.heart_broken_rounded,
    actionLabel: AppStrings.undo,
    onAction: () => favorites.toggleVolume(volumeId),
  );
}

/// Small heart shown on a section tile while it is in favorites.
class FavoriteBadge extends StatelessWidget {
  const FavoriteBadge({super.key, required this.volumeId, this.size = 18});

  final int volumeId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<FavoritesController, bool>((f) => f.hasVolume(volumeId));
    return AnimatedScale(
      scale: saved ? 1 : 0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: Icon(Icons.favorite_rounded, size: size, color: context.palette.scrollProgress),
    );
  }
}

/// Heart button that toggles the section in favorites.
class FavoriteVolumeButton extends StatelessWidget {
  const FavoriteVolumeButton({super.key, required this.volumeId});

  final int volumeId;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<FavoritesController, bool>((f) => f.hasVolume(volumeId));
    return IconButton(
      tooltip: saved ? AppStrings.removeFromFavorites : AppStrings.addToFavorites,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
        child: Icon(
          saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(saved),
          color: saved ? context.palette.scrollProgress : null,
        ),
      ),
      onPressed: () => toggleVolumeFavorite(context, volumeId),
    );
  }
}
