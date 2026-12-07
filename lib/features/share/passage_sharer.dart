import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_strings.dart';
import '../../shared/widgets/app_toast.dart';
import 'share_strings.dart';
import 'shared_passage.dart';
import 'widgets/passage_share_card.dart';

/// Shares a reader passage as plain text or as a framed image.
abstract final class PassageSharer {
  /// Output resolution: the 360-logical-pixel card becomes a 1080-pixel-wide PNG.
  static const _pixelRatio = 3.0;

  static Future<void> shareText(BuildContext context, SharedPassage passage) =>
      _guard(context, () => SharePlus.instance.share(
            ShareParams(text: '${passage.plainText}\n\n— ${ShareStrings.footer}'),
          ));

  /// Shows a preview of the image; the user confirms before the system share sheet opens.
  static Future<void> shareImage(BuildContext context, SharedPassage passage) => showDialog<void>(
        context: context,
        builder: (_) => _ImagePreviewDialog(passage: passage.fittedForImage()),
      );

  static Future<void> _guard(BuildContext context, Future<Object?> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (context.mounted) AppToast.show(context, ShareStrings.shareFailed, icon: Icons.error_outline_rounded);
    }
  }

  static Future<XFile> _renderPng(RenderRepaintBoundary boundary) async {
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ruqya_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
      return XFile(file.path, mimeType: 'image/png');
    } finally {
      image.dispose();
    }
  }
}

class _ImagePreviewDialog extends StatefulWidget {
  const _ImagePreviewDialog({required this.passage});

  final SharedPassage passage;

  @override
  State<_ImagePreviewDialog> createState() => _ImagePreviewDialogState();
}

class _ImagePreviewDialogState extends State<_ImagePreviewDialog> {
  final _boundary = GlobalKey();
  bool _busy = false;

  Future<void> _share(BuildContext buttonContext) async {
    setState(() => _busy = true);
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final boundary = _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final navigator = Navigator.of(context);

    await PassageSharer._guard(context, () async {
      final file = await PassageSharer._renderPng(boundary);
      return SharePlus.instance.share(ShareParams(files: [file], sharePositionOrigin: origin));
    });
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.62;
    return AlertDialog(
      title: const Text(ShareStrings.preview),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        // The card keeps its export size; the preview only scales it down to fit.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: RepaintBoundary(
            key: _boundary,
            child: PassageShareCard(passage: widget.passage),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        Builder(
          builder: (buttonContext) => FilledButton.icon(
            onPressed: _busy ? null : () => _share(buttonContext),
            icon: _busy
                ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.ios_share_rounded),
            label: const Text(ShareStrings.share),
          ),
        ),
      ],
    );
  }
}
