import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/group_icons.dart';
import '../../data/models/catalog.dart';
import '../../data/repositories/content_repository.dart';
import '../../shared/widgets/future_view.dart';
import '../../shared/widgets/section_header.dart';
import '../about/about_screen.dart';
import '../progress/progress_controller.dart';
import '../reader/reader_screen.dart';
import '../reminders/widgets/daily_plan_card.dart';
import '../search/search_screen.dart';
import '../settings/settings_controller.dart';
import '../settings/settings_screen.dart';
import 'widgets/continue_card.dart';
import 'widgets/volume_grid_tile.dart';
import 'widgets/volume_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<Catalog> _catalog = context.read<ContentRepository>().catalog();

  void _push(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  void _openVolume(VolumeSummary volume) => _push(ReaderScreen(summary: volume));

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final isGrid = settings.homeLayout == HomeLayout.grid;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        leading: IconButton(
          tooltip: AppStrings.about,
          icon: const Icon(Icons.info_outline_rounded),
          onPressed: () => _push(const AboutScreen()),
        ),
        actions: [
          IconButton(
            tooltip: isGrid ? AppStrings.listView : AppStrings.gridView,
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(isGrid ? Icons.view_agenda_rounded : Icons.grid_view_rounded, key: ValueKey(isGrid)),
            ),
            onPressed: settings.toggleHomeLayout,
          ),
          IconButton(
            tooltip: AppStrings.settings,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => _push(const SettingsScreen()),
          ),
        ],
      ),
      body: FutureView<Catalog>(
        future: _catalog,
        builder: (context, catalog) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _SearchBox(onTap: () => _push(const SearchScreen())),
            ),
            Selector<ProgressController, int?>(
              selector: (_, p) => p.lastVolumeId,
              builder: (context, lastId, _) {
                final last = lastId == null ? null : catalog.volumeById(lastId);
                if (last == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: ContinueCard(volume: last, onTap: () => _openVolume(last)),
                );
              },
            ),
            const DailyPlanCard(),
            for (final group in catalog.groups) ...[
              SectionHeader(title: group.title, icon: groupIcon(group.icon)),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: isGrid
                    ? _GroupGrid(key: const ValueKey('grid'), group: group, onOpen: _openVolume)
                    : _GroupList(key: const ValueKey('list'), group: group, onOpen: _openVolume),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GroupGrid extends StatelessWidget {
  const _GroupGrid({super.key, required this.group, required this.onOpen});

  final VolumeGroup group;
  final ValueChanged<VolumeSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    // Tiles grow with the interface font size so titles never overflow.
    final textFactor = MediaQuery.textScalerOf(context).scale(1);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 150 * textFactor.clamp(1.0, 1.6),
      ),
      itemCount: group.volumes.length,
      itemBuilder: (context, i) {
        final volume = group.volumes[i];
        return VolumeGridTile(volume: volume, icon: groupIcon(group.icon), onTap: () => onOpen(volume));
      },
    );
  }
}

class _GroupList extends StatelessWidget {
  const _GroupList({super.key, required this.group, required this.onOpen});

  final VolumeGroup group;
  final ValueChanged<VolumeSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, volume) in group.volumes.indexed) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            VolumeTile(volume: volume, onTap: () => onOpen(volume)),
          ],
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: muted),
              const SizedBox(width: 12),
              Expanded(
                child: Text(AppStrings.searchHint, style: theme.textTheme.bodyLarge?.copyWith(color: muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
