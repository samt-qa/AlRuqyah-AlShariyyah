import 'package:material_ui/material_ui.dart';

import '../../data/storage/preferences_store.dart';

/// Remounts [child] whenever the stored data set is replaced (see [PreferencesStore.markReplaced]),
/// so every controller is recreated from storage, whatever feature it belongs to.
///
/// The old tree is torn down one frame before the new one is built, so resources that allow
/// a single instance (e.g. the background audio player) are released before being recreated.
class DataReloadScope extends StatefulWidget {
  const DataReloadScope({super.key, required this.store, required this.child});

  final PreferencesStore store;
  final Widget child;

  @override
  State<DataReloadScope> createState() => _DataReloadScopeState();
}

class _DataReloadScopeState extends State<DataReloadScope> {
  late int _revision = widget.store.revision.value;
  bool _reloading = false;

  @override
  void initState() {
    super.initState();
    widget.store.revision.addListener(_onReplaced);
  }

  @override
  void dispose() {
    widget.store.revision.removeListener(_onReplaced);
    super.dispose();
  }

  void _onReplaced() {
    setState(() => _reloading = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _reloading = false;
        _revision = widget.store.revision.value;
      });
    });
  }

  @override
  Widget build(BuildContext context) =>
      _reloading ? const SizedBox.shrink() : KeyedSubtree(key: ValueKey(_revision), child: widget.child);
}
