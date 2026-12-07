import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_palette.dart';
import '../../../data/models/item_key.dart';
import '../../../data/models/volume.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../reader/widgets/content_widgets.dart';
import '../audio_strings.dart';
import '../data/recitation_source.dart';
import '../recitation_controller.dart';
import 'reciter_tile.dart';

/// Runs a playback request and reports a load failure (e.g. offline without downloads).
Future<void> _startRecitation(BuildContext context, Future<void> Function(RecitationController) start) async {
  try {
    await start(context.read<RecitationController>());
  } catch (_) {
    if (context.mounted) AppToast.show(context, AudioStrings.playbackError, icon: Icons.wifi_off_rounded);
  }
}

/// The surah label of a passage with its listen button at the end of the row.
class PassageHeader extends StatelessWidget {
  const PassageHeader({super.key, required this.itemKey, required this.block, required this.album});

  final ItemKey itemKey;
  final QuranBlock block;

  /// Title of the volume, shown in the media notification.
  final String album;

  @override
  Widget build(BuildContext context) {
    final passage = RecitationPassage.of(itemKey, block);
    return Row(
      children: [
        Expanded(child: SurahLabel(block: block)),
        if (passage != null) _PassagePlayButton(passage: passage, album: album),
      ],
    );
  }
}

class _PassagePlayButton extends StatelessWidget {
  const _PassagePlayButton({required this.passage, required this.album});

  final RecitationPassage passage;
  final String album;

  @override
  Widget build(BuildContext context) {
    final playing = context.select<RecitationController, bool>(
      (c) => c.currentKey == passage.key && c.isPlaying,
    );
    final gold = context.palette.gold;
    return IconButton(
      tooltip: playing ? AudioStrings.pause : AudioStrings.playPassage,
      visualDensity: VisualDensity.compact,
      color: gold,
      icon: Icon(playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_outline_rounded, size: 26),
      onPressed: () => _startRecitation(context, (c) => c.togglePassage(passage, album: album)),
    );
  }
}

/// Rings [child] (a reader card) in gold while its passage is being recited.
/// The ring is painted behind the card, so the card's read badge stays on top.
class NowPlayingFrame extends StatelessWidget {
  const NowPlayingFrame({super.key, required this.itemKey, required this.child});

  final ItemKey itemKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final current = context.select<RecitationController, bool>((c) => c.currentKey == itemKey);
    final gold = context.palette.gold;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: gold.withValues(alpha: current ? 0.9 : 0), spreadRadius: 2),
          BoxShadow(color: gold.withValues(alpha: current ? 0.25 : 0), blurRadius: 14, spreadRadius: 2),
        ],
      ),
      child: child,
    );
  }
}

/// Full-width card at the top of the reader that recites every Quran passage of the volume in
/// order, then turns into pause / resume while that volume is being recited.
class PlayVolumeCard extends StatelessWidget {
  const PlayVolumeCard({super.key, required this.passages, required this.album});

  /// Recitable passages of the volume, in reading order (see [passagesOf]); must not be empty.
  final List<RecitationPassage> passages;

  /// Title of the volume, shown in the media notification.
  final String album;

  int get _volumeId => passages.first.key.volumeId;

  @override
  Widget build(BuildContext context) {
    final state = context.select<RecitationController, ({bool active, bool playing, bool loading, String reciter})>(
      (c) {
        final active = c.currentKey?.volumeId == _volumeId;
        return (
          active: active,
          playing: active && c.isPlaying,
          loading: active && c.isLoading,
          reciter: c.reciter.name,
        );
      },
    );
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ayat = passages.fold<int>(0, (sum, p) => sum + p.block.ayat.length);

    final (icon, title) = state.playing
        ? (Icons.pause_rounded, AudioStrings.pause)
        : (Icons.play_arrow_rounded, state.active ? AudioStrings.resume : AudioStrings.playVolume);

    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.55),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => state.active
            ? context.read<RecitationController>().togglePlayPause()
            : _startRecitation(context, (c) => c.play(passages, album: album)),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                      child: SizedBox.square(
                        dimension: 48,
                        child: Icon(icon, color: scheme.onPrimary, size: 30),
                      ),
                    ),
                    if (state.loading)
                      CircularProgressIndicator(strokeWidth: 2.5, color: scheme.onPrimary.withValues(alpha: 0.8)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      AudioStrings.volumeSummary(state.reciter, ayat),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: AudioStrings.changeReciter,
                icon: const Icon(Icons.record_voice_over_outlined),
                onPressed: () => pickReciter(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
