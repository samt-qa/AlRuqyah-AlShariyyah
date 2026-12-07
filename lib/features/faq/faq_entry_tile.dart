import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_palette.dart';
import 'faq_screen.dart';
import 'faq_strings.dart';

/// A card tile that opens the «أسئلة شائعة» screen (used on the About and Settings screens).
class FaqEntryTile extends StatelessWidget {
  const FaqEntryTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(Icons.quiz_outlined, color: context.palette.gold),
        title: const Text(FaqStrings.title, style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: const Text(FaqStrings.entryHint),
        trailing: const Icon(Icons.chevron_left_rounded),
        onTap: () => Navigator.of(context).push(FaqScreen.route()),
      ),
    );
  }
}
