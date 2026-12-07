import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../audio_strings.dart';
import '../data/reciter.dart';
import '../recitation_controller.dart';

/// Shows the selected reciter and lets the user pick another one from a bottom sheet.
class ReciterTile extends StatelessWidget {
  const ReciterTile({super.key});

  Future<void> _pick(BuildContext context) async {
    final player = context.read<RecitationController>();
    final picked = await showModalBottomSheet<Reciter>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AudioStrings.chooseReciter, style: Theme.of(sheet).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final reciter in Reciter.all)
                ListTile(
                  title: Text(reciter.name),
                  trailing: reciter == player.reciter
                      ? Icon(Icons.check_circle_rounded, color: Theme.of(sheet).colorScheme.primary)
                      : null,
                  onTap: () => Navigator.pop(sheet, reciter),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked != null) player.setReciter(picked);
  }

  @override
  Widget build(BuildContext context) {
    final reciter = context.select<RecitationController, Reciter>((c) => c.reciter);
    return ListTile(
      leading: const Icon(Icons.record_voice_over_rounded),
      title: const Text(AudioStrings.reciter),
      subtitle: Text(reciter.name),
      trailing: const Icon(Icons.expand_more_rounded),
      onTap: () => _pick(context),
    );
  }
}
