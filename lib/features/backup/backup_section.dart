import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/arabic_numbers.dart';
import '../../data/storage/preferences_store.dart';
import '../../shared/widgets/app_toast.dart';
import '../../shared/widgets/settings_group.dart';
import 'backup_codec.dart';
import 'backup_service.dart';
import 'backup_strings.dart';

/// Settings block «النسخ الاحتياطي»: export all user data to a JSON file, or restore one.
class BackupSettingsSection extends StatelessWidget {
  const BackupSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      title: BackupStrings.section,
      icon: Icons.settings_backup_restore_rounded,
      tiles: [
        ListTile(
          leading: const Icon(Icons.upload_file_rounded),
          title: const Text(BackupStrings.exportTitle),
          subtitle: const Text(BackupStrings.exportHint),
          onTap: () => _BackupFlow(context).export(),
        ),
        ListTile(
          leading: const Icon(Icons.download_rounded),
          title: const Text(BackupStrings.importTitle),
          subtitle: const Text(BackupStrings.importHint),
          onTap: () => _BackupFlow(context).import(),
        ),
      ],
    );
  }
}

enum _ExportTarget { device, share }

/// UI orchestration of export / import around [BackupService].
class _BackupFlow {
  _BackupFlow(this.context)
      : _store = context.read<PreferencesStore>(),
        _service = BackupService(context.read<PreferencesStore>());

  final BuildContext context;
  final PreferencesStore _store;
  final BackupService _service;

  static const _mimeType = 'application/json';

  Future<void> export() async {
    final target = await showModalBottomSheet<_ExportTarget>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.save_alt_rounded),
              title: const Text(BackupStrings.saveToDevice),
              onTap: () => Navigator.pop(context, _ExportTarget.device),
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text(BackupStrings.shareFile),
              onTap: () => Navigator.pop(context, _ExportTarget.share),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (target == null || !context.mounted) return;

    final name = _service.fileName();
    final bytes = utf8.encode(_service.exportJson());
    try {
      switch (target) {
        case _ExportTarget.device:
          final saved = await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: _mimeType);
          if (saved != null) _toast(BackupStrings.exported);
        case _ExportTarget.share:
          await SharePlus.instance.share(
            ShareParams(
              subject: BackupStrings.shareSubject,
              files: [XFile.fromData(bytes, mimeType: _mimeType, name: name)],
              fileNameOverrides: [name],
            ),
          );
      }
    } catch (_) {
      _toast(BackupStrings.exportFailed, icon: Icons.error_outline_rounded);
    }
  }

  Future<void> import() async {
    final BackupSnapshot snapshot;
    try {
      // FileType.any: many Android providers report .json files as octet-stream.
      final files = await FilePicker.pickFiles();
      if (files.isEmpty) return;
      snapshot = BackupCodec.decode(utf8.decode(await files.first.readAsBytes()));
    } on BackupFormatException catch (e) {
      return _toast(BackupStrings.error(e.error), icon: Icons.error_outline_rounded);
    } catch (_) {
      return _toast(BackupStrings.readFailed, icon: Icons.error_outline_rounded);
    }

    if (!context.mounted || !await _confirm(snapshot)) return;
    await _service.restore(snapshot);
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded),
          title: const Text(BackupStrings.restored),
          content: const Text(BackupStrings.restoredBody),
          actions: [
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text(BackupStrings.ok)),
          ],
        ),
      );
    }
    // Recreates every controller from the restored storage (see DataReloadScope).
    _store.markReplaced();
  }

  Future<bool> _confirm(BackupSnapshot snapshot) async {
    final d = snapshot.createdAt.toLocal();
    final date = '${d.day.toArabicDigits}/${d.month.toArabicDigits}/${d.year.toArabicDigits}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.settings_backup_restore_rounded),
        title: const Text(BackupStrings.confirmTitle),
        content: Text(BackupStrings.confirmBody(date, snapshot.entries.length.toArabicDigits)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(BackupStrings.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text(BackupStrings.restore)),
        ],
      ),
    );
    return confirmed ?? false;
  }

  void _toast(String message, {IconData icon = Icons.check_circle_rounded}) {
    if (context.mounted) AppToast.show(context, message, icon: icon);
  }
}
