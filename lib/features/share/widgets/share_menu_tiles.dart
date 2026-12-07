import 'package:material_ui/material_ui.dart';

import '../passage_sharer.dart';
import '../share_strings.dart';
import '../shared_passage.dart';

/// «مشاركة كصورة» and «مشاركة النص» rows for an item's bottom-sheet menu.
/// Each closes the sheet, then shares from [hostContext] (the screen that opened the sheet,
/// which outlives it).
class ShareMenuTiles extends StatelessWidget {
  const ShareMenuTiles({super.key, required this.passage, required this.hostContext});

  final SharedPassage passage;
  final BuildContext hostContext;

  void _run(BuildContext sheet, Future<void> Function(BuildContext, SharedPassage) action) {
    Navigator.pop(sheet);
    action(hostContext, passage);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.image_outlined),
          title: const Text(ShareStrings.shareAsImage),
          onTap: () => _run(context, PassageSharer.shareImage),
        ),
        ListTile(
          leading: const Icon(Icons.share_rounded),
          title: const Text(ShareStrings.shareText),
          onTap: () => _run(context, PassageSharer.shareText),
        ),
      ],
    );
  }
}
