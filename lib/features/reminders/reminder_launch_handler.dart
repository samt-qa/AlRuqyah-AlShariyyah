import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/catalog.dart';
import '../../data/repositories/content_repository.dart';
import '../reader/reader_screen.dart';
import 'reminder_notifications.dart';

/// Opens [volume] in the reader.
void pushReader(BuildContext context, VolumeSummary volume) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReaderScreen(summary: volume)));

/// Wraps the home route and opens the reader when the user taps a reminder notification —
/// both when the tap launched the app (cold start) and while it is running.
class ReminderLaunchHandler extends StatefulWidget {
  const ReminderLaunchHandler({super.key, required this.child});

  final Widget child;

  @override
  State<ReminderLaunchHandler> createState() => _ReminderLaunchHandlerState();
}

class _ReminderLaunchHandlerState extends State<ReminderLaunchHandler> {
  late final StreamSubscription<int> _taps;

  @override
  void initState() {
    super.initState();
    final notifications = ReminderNotifications.instance;
    _taps = notifications.taps.listen(_open);
    final launchVolume = notifications.takeLaunchVolume();
    if (launchVolume != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _open(launchVolume));
    }
  }

  @override
  void dispose() {
    _taps.cancel();
    super.dispose();
  }

  Future<void> _open(int volumeId) async {
    final catalog = await context.read<ContentRepository>().catalog();
    final volume = catalog.volumeById(volumeId);
    if (!mounted || volume == null) return;
    pushReader(context, volume);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
