import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_palette.dart';
import '../../core/utils/arabic_numbers.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/app_toast.dart';
import '../../shared/widgets/section_header.dart';
import 'audio_strings.dart';
import 'data/reciter.dart';
import 'download_controller.dart';
import 'recitation_controller.dart';
import 'widgets/reciter_tile.dart';

/// Manages offline recitations of the selected reciter: per volume or all at once.
class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  Reciter? _scanned;

  /// Rescans the disk whenever the selected reciter changes.
  void _ensureScanned(Reciter reciter) {
    if (_scanned == reciter) return;
    _scanned = reciter;
    context.read<AudioDownloadController>().refresh(reciter);
  }

  Future<void> _download(Reciter reciter, int? volumeId) async {
    final result = await context.read<AudioDownloadController>().download(reciter, volumeId: volumeId);
    if (!mounted) return;
    final (message, icon) = switch (result) {
      DownloadResult.completed => (AudioStrings.downloadDone, Icons.download_done_rounded),
      DownloadResult.cancelled => (AudioStrings.downloadCancelled, Icons.cancel_outlined),
      DownloadResult.failed => (AudioStrings.downloadFailed, Icons.wifi_off_rounded),
      DownloadResult.busy => (AudioStrings.busy, Icons.hourglass_top_rounded),
    };
    AppToast.show(context, message, icon: icon);
  }

  Future<void> _delete(Reciter reciter, int? volumeId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text(AudioStrings.delete),
        content: Text(volumeId == null ? AudioStrings.deleteAllConfirm : AudioStrings.deleteVolumeConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text(AudioStrings.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text(AudioStrings.delete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final deleted = await context.read<AudioDownloadController>().delete(reciter, volumeId: volumeId);
    if (!mounted) return;
    AppToast.show(
      context,
      deleted ? AudioStrings.deleted : AudioStrings.busy,
      icon: deleted ? Icons.delete_outline_rounded : Icons.hourglass_top_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reciter = context.select<RecitationController, Reciter>((c) => c.reciter);
    _ensureScanned(reciter);
    final downloads = context.watch<AudioDownloadController>();

    return Scaffold(
      appBar: AppBar(title: const Text(AudioStrings.downloads)),
      body: ListView(
        padding: ContentWidth.padding(context, top: 8, bottom: 32),
        children: [
          const Card(clipBehavior: Clip.antiAlias, child: ReciterTile()),
          if (!downloads.isReady)
            const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
          else ...[
            _SummaryCard(
              downloads: downloads,
              onDownload: () => _download(reciter, null),
              onDelete: () => _delete(reciter, null),
            ),
            const SectionHeader(title: AudioStrings.volumes),
            for (final volume in downloads.volumes)
              _VolumeTile(
                title: volume.title,
                volumeId: volume.id,
                downloads: downloads,
                onDownload: () => _download(reciter, volume.id),
                onDelete: () => _delete(reciter, volume.id),
              ),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.downloads,
    required this.onDownload,
    required this.onDelete,
  });

  final AudioDownloadController downloads;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final downloadingAll = downloads.isDownloading();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.sd_storage_outlined, color: context.palette.gold),
                const SizedBox(width: 10),
                Expanded(child: Text(AudioStrings.usedSpace, style: theme.textTheme.bodyLarge)),
                Text(
                  '${_megabytes(downloads.usedBytes)} ${AudioStrings.megabyte}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Progress(downloads: downloads, volumeId: null),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: downloadingAll
                      ? OutlinedButton.icon(
                          onPressed: downloads.cancel,
                          icon: const Icon(Icons.close_rounded),
                          label: const Text(AudioStrings.cancelDownload),
                        )
                      : FilledButton.icon(
                          onPressed: downloads.isComplete() ? null : onDownload,
                          icon: const Icon(Icons.download_rounded),
                          label: Text(downloads.isComplete() ? AudioStrings.downloaded : AudioStrings.downloadAll),
                        ),
                ),
                if (downloads.usedBytes > 0) ...[
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: AudioStrings.deleteAll,
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// «١٢٫٥» for 12.5 MB: one decimal below 10 MB, whole numbers above.
  static String _megabytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    final text = mb < 10 ? mb.toStringAsFixed(1) : mb.round().toString();
    return text.split('.').map((part) => int.parse(part).toArabicDigits).join('٫');
  }
}

class _VolumeTile extends StatelessWidget {
  const _VolumeTile({
    required this.title,
    required this.volumeId,
    required this.downloads,
    required this.onDownload,
    required this.onDelete,
  });

  final String title;
  final int volumeId;
  final AudioDownloadController downloads;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final complete = downloads.isComplete(volumeId);
    final Widget action;
    if (downloads.isDownloading(volumeId)) {
      action = IconButton(
        tooltip: AudioStrings.cancelDownload,
        onPressed: downloads.cancel,
        icon: const Icon(Icons.close_rounded),
      );
    } else if (complete) {
      action = IconButton(tooltip: AudioStrings.delete, onPressed: onDelete, icon: const Icon(Icons.delete_outline_rounded));
    } else {
      action = IconButton(
        tooltip: AudioStrings.download,
        onPressed: downloads.task == null ? onDownload : null,
        icon: const Icon(Icons.download_rounded),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 4, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (complete) ...[
                        Icon(Icons.download_done_rounded, size: 18, color: context.palette.readAccent),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _Progress(downloads: downloads, volumeId: volumeId),
                ],
              ),
            ),
            action,
          ],
        ),
      ),
    );
  }
}

/// Ayat downloaded out of the total, with a thin bar.
class _Progress extends StatelessWidget {
  const _Progress({required this.downloads, required this.volumeId});

  final AudioDownloadController downloads;
  final int? volumeId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = downloads.downloadedAyat(volumeId);
    final total = downloads.totalAyat(volumeId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            minHeight: 5,
            color: done == total ? context.palette.readAccent : theme.colorScheme.primary,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AudioStrings.ayatProgress(done.toArabicDigits, total.toArabicDigits),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
