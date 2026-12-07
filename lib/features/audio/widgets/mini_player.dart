import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../../shared/widgets/app_toast.dart';
import '../audio_strings.dart';
import '../data/playlist_layout.dart';
import '../recitation_controller.dart';

/// Compact player docked at the bottom of the reader while a recitation is loaded.
/// Meant for [Scaffold.bottomNavigationBar], so floating buttons stay above it.
class RecitationMiniPlayer extends StatefulWidget {
  const RecitationMiniPlayer({super.key});

  @override
  State<RecitationMiniPlayer> createState() => _RecitationMiniPlayerState();
}

class _RecitationMiniPlayerState extends State<RecitationMiniPlayer> {
  late final StreamSubscription<Object> _errors;

  @override
  void initState() {
    super.initState();
    _errors = context.read<RecitationController>().errors.listen((_) {
      if (mounted) AppToast.show(context, AudioStrings.playbackError, icon: Icons.wifi_off_rounded);
    });
  }

  @override
  void dispose() {
    _errors.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = context.select<RecitationController, bool>((c) => c.isActive);
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: active ? const _PlayerBar() : const SizedBox(width: double.infinity),
    );
  }
}

class _PlayerBar extends StatelessWidget {
  const _PlayerBar();

  @override
  Widget build(BuildContext context) {
    final player = context.watch<RecitationController>();
    final passage = player.currentPassage;
    final theme = Theme.of(context);
    final palette = context.palette;
    final position = player.position;
    final subtitle = [
      player.reciter.name,
      if (position.count > 1) '${position.index.toArabicDigits}/${position.count.toArabicDigits}',
    ].join(' · ');

    return Container(
      decoration: BoxDecoration(
        color: palette.readerSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: palette.cardBorder)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
          child: Row(
            children: [
              Icon(Icons.graphic_eq_rounded, color: palette.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      passage?.title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              _Controls(player: player),
            ],
          ),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.player});

  final RecitationController player;

  @override
  Widget build(BuildContext context) {
    // Media transport controls keep their conventional left-to-right order in RTL.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: AudioStrings.previous,
            visualDensity: VisualDensity.compact,
            onPressed: player.hasPrevious ? player.previous : null,
            icon: const Icon(Icons.skip_previous_rounded),
          ),
          SizedBox.square(
            dimension: 44,
            child: player.isLoading && !player.isPlaying
                ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2.5))
                : IconButton.filled(
                    tooltip: player.isPlaying ? AudioStrings.pause : AudioStrings.play,
                    onPressed: player.togglePlayPause,
                    icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  ),
          ),
          IconButton(
            tooltip: AudioStrings.next,
            visualDensity: VisualDensity.compact,
            onPressed: player.hasNext ? player.next : null,
            icon: const Icon(Icons.skip_next_rounded),
          ),
          _RepeatMenu(player: player),
          IconButton(
            tooltip: AudioStrings.stop,
            visualDensity: VisualDensity.compact,
            onPressed: player.stop,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

/// Passage repeat count plus whole-playlist looping.
class _RepeatMenu extends StatelessWidget {
  const _RepeatMenu({required this.player});

  final RecitationController player;

  /// Menu value for the playlist-loop toggle (repeat counts are 0 or positive).
  static const _loopValue = -1;

  @override
  Widget build(BuildContext context) {
    final repeating = player.repeat != 1 || player.loopPlaylist;
    final color = repeating ? Theme.of(context).colorScheme.primary : null;
    return PopupMenuButton<int>(
      tooltip: AudioStrings.repeat,
      onSelected: (value) =>
          value == _loopValue ? player.setLoopPlaylist(!player.loopPlaylist) : player.setRepeat(value),
      itemBuilder: (_) => [
        for (final option in repeatOptions)
          CheckedPopupMenuItem(value: option, checked: player.repeat == option, child: Text(AudioStrings.repeatLabel(option))),
        const PopupMenuDivider(),
        CheckedPopupMenuItem(value: _loopValue, checked: player.loopPlaylist, child: const Text(AudioStrings.loopPlaylist)),
      ],
      icon: Badge(
        isLabelVisible: player.repeat != 1,
        label: Text(AudioStrings.repeatShort(player.repeat)),
        child: Icon(player.loopPlaylist ? Icons.repeat_on_rounded : Icons.repeat_rounded, color: color),
      ),
    );
  }
}
