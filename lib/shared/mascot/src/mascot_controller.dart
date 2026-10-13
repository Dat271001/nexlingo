import 'package:flutter/services.dart';
import 'package:rive/rive.dart' as rive;
import '../nexlingo_mascot_state.dart';

/// Per-instance painter. Kept below the shared widget, never owned by a feature.
final class MascotController extends rive.BasicArtboardPainter {
  MascotController._(
    this._file,
    this.artboard,
    this._machine,
    this._mode,
    this._replay,
  );

  final rive.File _file;
  @override
  final rive.Artboard artboard;
  final rive.StateMachine _machine;
  final rive.NumberInput _mode;
  final rive.TriggerInput? _replay;
  bool _active = false;
  bool _disposed = false;

  static Future<MascotController?> load(AssetBundle bundle) async {
    rive.File? file;
    rive.Artboard? artboard;
    rive.StateMachine? machine;
    rive.NumberInput? mode;
    try {
      final bytes = await bundle.load('assets/rive/nexlingo_mascot.riv');
      // Simple vectors need no offscreen native render texture.
      file = await rive.File.decode(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        riveFactory: rive.Factory.flutter,
      );
      artboard = file?.artboard('NexLingoMascot');
      machine = artboard?.stateMachine('MascotStateMachine');
      // Modes select expressions; the optional trigger replays explicit reactions.
      // ignore: deprecated_member_use
      mode = machine?.number('mode');
      if (file != null && artboard != null && machine != null && mode != null) {
        machine.advanceAndApply(0);
        return MascotController._(
          file,
          artboard,
          machine,
          mode,
          // ignore: deprecated_member_use
          machine.trigger('replay'),
        );
      }
    } catch (_) {
      // Branding must not prevent the learner from using the screen.
    }
    mode?.dispose();
    machine?.dispose();
    artboard?.dispose();
    file?.dispose();
    return null;
  }

  void show(NexLingoMascotState state) {
    if (_disposed) return;
    final value = switch (state) {
      NexLingoMascotState.idle => 0.0,
      NexLingoMascotState.greeting => 1.0,
      NexLingoMascotState.thinking => 2.0,
      NexLingoMascotState.listening => 3.0,
      NexLingoMascotState.speaking => 4.0,
      NexLingoMascotState.success => 5.0,
      NexLingoMascotState.celebrating => 6.0,
      NexLingoMascotState.encouraging => 7.0,
    };
    if (_mode.value == value) return;
    _mode.value = value;
    if (_active) scheduleRepaint();
  }

  bool get active => _active;

  /// Explicit reaction only; normal rebuilds and lifecycle resumes use show.
  void replay() {
    if (_disposed || !_active) return;
    _replay?.fire();
    scheduleRepaint();
  }

  set active(bool value) {
    if (_disposed || _active == value) return;
    _active = value;
    scheduleRepaint();
  }

  @override
  bool advance(double elapsedSeconds) =>
      !_disposed && _active && _machine.advanceAndApply(elapsedSeconds);

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _active = false;
    _replay?.dispose();
    _mode.dispose();
    _machine.dispose();
    artboard.dispose();
    _file.dispose();
    super.dispose();
  }
}
