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

/// App bar action that recites every Quran passage of the volume, in order.
class PlayVolumeButton extends StatelessWidget {
  const PlayVolumeButton({super.key, required this.volume, required this.album});

  final Future<Volume> volume;
  final String album;

  Future<void> _play(BuildContext context) async {
    final passages = passagesOf(await volume);
    if (!context.mounted) return;
    if (passages.isEmpty) {
      AppToast.show(context, AudioStrings.noPassages, icon: Icons.info_outline_rounded);
      return;
    }
    await _startRecitation(context, (c) => c.play(passages, album: album));
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AudioStrings.playVolume,
      icon: const Icon(Icons.headphones_rounded),
      onPressed: () => _play(context),
    );
  }
}
