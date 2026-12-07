import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../settings/settings_controller.dart';

/// Re-evaluates the night schedule when the app returns to the foreground: the
/// controller's boundary timer cannot fire while the process is suspended.
class NightScheduleWatcher extends StatefulWidget {
  const NightScheduleWatcher({super.key, required this.child});

  final Widget child;

  @override
  State<NightScheduleWatcher> createState() => _NightScheduleWatcherState();
}

class _NightScheduleWatcherState extends State<NightScheduleWatcher> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<SettingsController>().reevaluateNightSchedule(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
