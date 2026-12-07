import 'dart:async';

import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/catalog.dart';
import '../../data/repositories/content_repository.dart';
import '../progress/progress_controller.dart';
import '../reader/reader_screen.dart';
import 'home_widgets_service.dart';

/// Keeps the home-screen widgets in sync with the app and opens the volume a widget
/// was tapped on. Must sit below the app's [Navigator] (e.g. as `MaterialApp.home`).
///
/// Widgets are refreshed on start, on every resume and (debounced) when progress changes.
class HomeWidgetsBridge extends StatefulWidget {
  const HomeWidgetsBridge({super.key, required this.child});

  final Widget child;

  @override
  State<HomeWidgetsBridge> createState() => _HomeWidgetsBridgeState();
}

class _HomeWidgetsBridgeState extends State<HomeWidgetsBridge> {
  static const _debounce = Duration(milliseconds: 600);

  late final ProgressController _progress = context.read<ProgressController>();
  late final ContentRepository _repository = context.read<ContentRepository>();
  late final HomeWidgetsService _service = HomeWidgetsService(_repository);

  AppLifecycleListener? _lifecycle;
  StreamSubscription<Uri?>? _clicks;
  Timer? _pending;

  @override
  void initState() {
    super.initState();
    if (!HomeWidgetsService.isSupported) return;

    _lifecycle = AppLifecycleListener(onResume: _syncAll);
    _progress.addListener(_onProgressChanged);
    _clicks = HomeWidget.widgetClicked.listen(_openFromWidget);
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_openFromWidget, onError: _log);
    _syncAll();
  }

  @override
  void dispose() {
    _pending?.cancel();
    _clicks?.cancel();
    _lifecycle?.dispose();
    if (HomeWidgetsService.isSupported) _progress.removeListener(_onProgressChanged);
    super.dispose();
  }

  void _onProgressChanged() {
    _pending?.cancel();
    _pending = Timer(_debounce, () => _guard((catalog) => _service.updateContinueReading(catalog, _progress)));
  }

  void _syncAll() => _guard((catalog) async {
        await _service.updateContinueReading(catalog, _progress);
        await _service.updateDailyPassage(catalog, DateTime.now());
      });

  Future<void> _openFromWidget(Uri? uri) async {
    final id = HomeWidgetsService.volumeIdOf(uri);
    if (id == null) return;
    final summary = (await _repository.catalog()).volumeById(id);
    if (summary == null || !mounted) return;
    // A widget tap acts as a deep link: show the volume straight above the home screen.
    Navigator.of(context)
      ..popUntil((route) => route.isFirst)
      ..push(MaterialPageRoute<void>(builder: (_) => ReaderScreen(summary: summary)));
  }

  /// Widget sync is best-effort: a failure must never surface in the UI.
  Future<void> _guard(Future<void> Function(Catalog catalog) task) async {
    try {
      await task(await _repository.catalog());
    } on PlatformException catch (e) {
      _log(e);
    } on MissingPluginException catch (e) {
      _log(e);
    }
  }

  static void _log(Object error) => debugPrint('HomeWidgets: $error');

  @override
  Widget build(BuildContext context) => widget.child;
}
