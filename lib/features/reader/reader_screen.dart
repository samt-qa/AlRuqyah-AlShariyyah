import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models/catalog.dart';
import '../../data/models/volume.dart';
import '../../data/repositories/content_repository.dart';
import '../../shared/widgets/app_toast.dart';
import '../../shared/widgets/future_view.dart';
import '../../shared/widgets/progress_ring.dart';
import '../../shared/widgets/scroll_progress.dart';
import '../../shared/widgets/section_header.dart';
import '../favorites/favorite_actions.dart';
import '../favorites/favorites_controller.dart';
import '../progress/progress_controller.dart';
import '../settings/settings_controller.dart';
import 'widgets/content_widgets.dart';
import 'widgets/flash_highlight.dart';
import 'widgets/readable_card.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.summary, this.initialItem});

  final VolumeSummary summary;

  /// When set (e.g. from search or favorites), the reader scrolls to this item and highlights it.
  final ItemKey? initialItem;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final Future<Volume> _volume = context.read<ContentRepository>().volume(widget.summary.id);

  final _scroll = ScrollController();
  final _targetKey = GlobalKey();
  bool _didJump = false;

  int get _volumeId => widget.summary.id;

  @override
  void initState() {
    super.initState();
    context.read<ProgressController>().markOpened(_volumeId);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toggle(ItemKey key) {
    final progress = context.read<ProgressController>();
    final nowRead = progress.toggle(key);

    if (context.read<SettingsController>().haptics) {
      nowRead ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    }

    final completed = nowRead && progress.readCount(_volumeId) >= widget.summary.totalItems;
    _showSnack(
      completed ? AppStrings.completed : (nowRead ? AppStrings.markedRead : AppStrings.unmarked),
      undo: () => progress.setRead(key, read: !nowRead),
      icon: completed
          ? Icons.emoji_events_rounded
          : (nowRead ? Icons.check_circle_rounded : Icons.remove_done_rounded),
    );
  }

  /// Long-press menu shared by Quran passages and athkar.
  Future<void> _showItemMenu(ItemKey key, String copyText) async {
    final favorites = context.read<FavoritesController>();
    final saved = favorites.hasItem(key);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(saved ? Icons.bookmark_remove_rounded : Icons.bookmark_add_rounded),
              title: Text(saved ? AppStrings.removeFromFavorites : AppStrings.addToFavorites),
              onTap: () {
                Navigator.pop(sheet);
                final added = favorites.toggleItem(key);
                _showSnack(added ? AppStrings.addedToFavorites : AppStrings.removedFromFavorites,
                    undo: () => favorites.toggleItem(key),
                    icon: added ? Icons.bookmark_added_rounded : Icons.bookmark_remove_rounded);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text(AppStrings.copy),
              onTap: () {
                Navigator.pop(sheet);
                _copy(copyText);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _showSnack(AppStrings.copied, icon: Icons.content_copy_rounded);
  }

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.resetProgress),
        content: const Text(AppStrings.resetProgressConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(AppStrings.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text(AppStrings.confirm)),
        ],
      ),
    );
    if (ok == true && mounted) {
      context.read<ProgressController>().resetVolume(_volumeId);
      _showSnack(AppStrings.progressCleared, icon: Icons.restart_alt_rounded);
    }
  }

  void _showSnack(String message, {VoidCallback? undo, IconData icon = Icons.check_circle_rounded}) {
    AppToast.show(context, message, icon: icon, actionLabel: undo == null ? null : AppStrings.undo, onAction: undo);
  }

  @override
  Widget build(BuildContext context) {
    final done = context.select<ProgressController, int>((p) => p.readCount(_volumeId));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.summary.title),
        bottom: ScrollProgressBar(controller: _scroll),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Center(child: ProgressRing(done: done, total: widget.summary.totalItems, size: 34)),
          ),
          FavoriteVolumeButton(volumeId: _volumeId),
          PopupMenuButton<void>(
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: _confirmReset,
                child: const ListTile(
                  leading: Icon(Icons.restart_alt_rounded),
                  title: Text(AppStrings.resetProgress),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: BackToTopButton(controller: _scroll, tooltip: AppStrings.backToTop),
      body: FutureView<Volume>(
        future: _volume,
        builder: (context, volume) {
          final entries = _buildEntries(volume);
          final targetIndex = entries.indexWhere((e) => e.key != null && e.key == widget.initialItem);
          _scheduleJump(targetIndex >= 0);
          // A volume is a few dozen items: laying them all out gives an exact scroll extent,
          // so the reading bar is precise and jumping to an item is reliable.
          return SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, entry) in entries.indexed)
                  if (i == targetIndex)
                    KeyedSubtree(key: _targetKey, child: entry.build(context))
                  else if (entry.key != null && entry.key == widget.initialItem && entry.isItem)
                    FlashHighlight(child: entry.build(context))
                  else
                    entry.build(context),
              ],
            ),
          );
        },
      ),
    );
  }

  void _scheduleJump(bool hasTarget) {
    if (_didJump || !hasTarget) return;
    _didJump = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _targetKey.currentContext;
      if (target == null || !mounted) return;
      Scrollable.ensureVisible(target, alignment: 0.05, duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic);
    });
  }

  /// Flattens the volume into entries; [_Entry.key] links a surah label and its card to their item.
  List<_Entry> _buildEntries(Volume volume) {
    final entries = <_Entry>[
      _Entry((_) => InfoText(text: volume.description)),
      if (volume.intro case final intro?) _Entry((_) => InfoText(text: intro, isNote: true)),
    ];

    for (final (s, section) in volume.sections.indexed) {
      entries.add(_Entry((_) => SectionHeader(title: section.title)));
      if (section.note case final note?) entries.add(_Entry((_) => InfoText(text: note, isNote: true)));

      for (final (b, block) in section.blocks.indexed) {
        switch (block) {
          case QuranBlock():
            final key = ItemKey(volumeId: _volumeId, section: s, block: b);
            entries.add(_Entry((_) => SurahLabel(block: block), key: key));
            entries.add(_Entry(key: key, isItem: true, (_) => _spaced(ReadableCard(
                  itemKey: key,
                  onToggle: _toggle,
                  child: PassageText(block: block),
                  onLongPress: () => _showItemMenu(key, 
                    '${block.ayat.map((a) => '${a.text} ﴿${a.number}﴾').join(' ')}\n[${block.surah} - ${block.range}]',
                  ),
                ))));
          case AtharBlock():
            final key = ItemKey(volumeId: _volumeId, section: s, block: b);
            entries.add(_Entry(key: key, isItem: true, (_) => _spaced(ReadableCard(
                  itemKey: key,
                  onToggle: _toggle,
                  onLongPress: () => _showItemMenu(key, block.text),
                  child: AtharContent(block: block),
                ))));
          case TextBlock():
            entries.add(_Entry((_) => InfoText(text: block.text, isNote: block.isNote)));
        }
      }
    }
    return entries;
  }

  Widget _spaced(Widget child) => Padding(padding: const EdgeInsets.only(bottom: 10), child: child);
}

/// One row of the reader. [key] ties the surah label and the card of an item together.
class _Entry {
  const _Entry(this.build, {this.key, this.isItem = false});

  final WidgetBuilder build;
  final ItemKey? key;

  /// True for the readable card itself (not its label).
  final bool isItem;
}
