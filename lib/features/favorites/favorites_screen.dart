import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models/catalog.dart';
import '../../data/models/volume.dart';
import '../../data/repositories/content_repository.dart';
import '../../shared/widgets/app_toast.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/future_view.dart';
import '../../shared/widgets/section_header.dart';
import '../home/widgets/volume_tile.dart';
import '../reader/reader_screen.dart';
import '../reader/widgets/content_widgets.dart';
import 'favorites_controller.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesController>();
    final repository = context.read<ContentRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.favoritesTitle)),
      body: favorites.isEmpty
          ? const _EmptyState()
          : FutureView<Catalog>(
              future: repository.catalog(),
              builder: (context, catalog) {
                final volumes = favorites.volumes.map(catalog.volumeById).whereType<VolumeSummary>().toList();
                final items = favorites.items;
                return ListView(
                  padding: ContentWidth.padding(context, bottom: 24),
                  children: [
                    if (volumes.isNotEmpty) ...[
                      const SectionHeader(title: AppStrings.savedVolumes),
                      for (final v in volumes)
                        Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          clipBehavior: Clip.antiAlias,
                          child: VolumeTile(volume: v, onTap: () => _open(context, v)),
                        ),
                    ],
                    if (items.isNotEmpty) ...[
                      const SectionHeader(title: AppStrings.savedItems),
                      for (final key in items)
                        _SavedItem(
                          key: ValueKey(key.id),
                          itemKey: key,
                          summary: catalog.volumeById(key.volumeId),
                        ),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

void _open(BuildContext context, VolumeSummary summary, {ItemKey? item}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => ReaderScreen(summary: summary, initialItem: item)),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border, size: 64, color: theme.colorScheme.primary.withValues(alpha: 0.6)),
            const SizedBox(height: 16),
            Text(AppStrings.favoritesEmpty, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              AppStrings.favoritesEmptyHint,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedItem extends StatelessWidget {
  const _SavedItem({super.key, required this.itemKey, required this.summary});

  final ItemKey itemKey;
  final VolumeSummary? summary;

  void _remove(BuildContext context) {
    final favorites = context.read<FavoritesController>();
    final index = favorites.items.indexOf(itemKey);
    favorites.removeItem(itemKey);
    AppToast.show(
      context,
      AppStrings.removedFromFavorites,
      icon: Icons.bookmark_remove_rounded,
      actionLabel: AppStrings.undo,
      onAction: () => favorites.restoreItem(itemKey, index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    if (summary == null) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return FutureBuilder<Volume>(
      future: context.read<ContentRepository>().volume(itemKey.volumeId),
      builder: (context, snapshot) {
        final volume = snapshot.data;
        if (volume == null) return const SizedBox.shrink();
        if (itemKey.section < 0 || itemKey.section >= volume.sections.length) return const SizedBox.shrink();
        final blocks = volume.sections[itemKey.section].blocks;
        if (itemKey.block < 0 || itemKey.block >= blocks.length) return const SizedBox.shrink();
        final block = blocks[itemKey.block];

        final Widget content = switch (block) {
          QuranBlock() => PassageText(block: block),
          AtharBlock() => AtharContent(block: block),
          TextBlock() => Text(block.text, style: theme.textTheme.bodyLarge),
        };

        return Dismissible(
          key: ValueKey('dismiss-${itemKey.id}'),
          onDismissed: (_) => _remove(context),
          background: Container(
            color: theme.colorScheme.errorContainer,
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Icon(Icons.bookmark_remove, color: theme.colorScheme.onErrorContainer),
          ),
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _open(context, summary, item: itemKey),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            volume.title,
                            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (block is QuranBlock) SurahLabel(block: block),
                        IconButton(
                          tooltip: AppStrings.removeFromFavorites,
                          icon: const Icon(Icons.bookmark_remove),
                          onPressed: () => _remove(context),
                        ),
                      ],
                    ),
                    Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: content),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
