import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/section_header.dart';
import '../audio_strings.dart';
import '../data/playlist_layout.dart';
import '../downloads_screen.dart';
import '../recitation_controller.dart';
import 'reciter_tile.dart';

/// «التلاوة الصوتية» block of the settings screen: reciter, repetition and downloads.
class AudioSettingsSection extends StatelessWidget {
  const AudioSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<RecitationController>();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: AudioStrings.sectionTitle, icon: Icons.headphones_rounded),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ReciterTile(),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(AudioStrings.defaultRepeat, style: theme.textTheme.bodyLarge),
                    Text(
                      AudioStrings.repeatHint,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: [
                        for (final option in repeatOptions)
                          ButtonSegment(
                            value: option,
                            label: Text(AudioStrings.repeatShort(option)),
                            tooltip: AudioStrings.repeatLabel(option),
                          ),
                      ],
                      selected: {player.repeat},
                      onSelectionChanged: (value) => player.setRepeat(value.single),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                value: player.loopPlaylist,
                onChanged: player.setLoopPlaylist,
                secondary: const Icon(Icons.repeat_rounded),
                title: const Text(AudioStrings.loopPlaylist),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.download_for_offline_outlined),
                title: const Text(AudioStrings.downloads),
                subtitle: const Text(AudioStrings.downloadsHint),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const DownloadsScreen())),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
