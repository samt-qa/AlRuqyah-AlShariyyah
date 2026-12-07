import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Device-level side effects of the focus mode, separated so the controller stays testable.
class FocusSystemEffects {
  const FocusSystemEffects();

  /// Hides the status and navigation bars and keeps the screen on.
  Future<void> enter() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await WakelockPlus.enable();
  }

  /// Restores the app's normal edge-to-edge system bars and lets the screen sleep again.
  Future<void> exit() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await WakelockPlus.disable();
  }
}

/// State of one reader's focus mode: whether it is on and whether auto-scroll is running.
/// Owned by the reader screen; [dispose] always restores the system UI and releases the wakelock.
class FocusModeController extends ChangeNotifier {
  FocusModeController({FocusSystemEffects? effects}) : _effects = effects ?? const FocusSystemEffects();

  final FocusSystemEffects _effects;

  bool _active = false;
  bool _playing = false;

  bool get active => _active;
  bool get playing => _playing;

  void enter() {
    if (_active) return;
    _active = true;
    notifyListeners();
    _effects.enter();
  }

  void exit() {
    if (!_active) return;
    _active = false;
    _playing = false;
    notifyListeners();
    _effects.exit();
  }

  void togglePlaying() => _setPlaying(!_playing);

  void pause() => _setPlaying(false);

  void _setPlaying(bool value) {
    if (!_active || value == _playing) return;
    _playing = value;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_active) _effects.exit();
    super.dispose();
  }
}
