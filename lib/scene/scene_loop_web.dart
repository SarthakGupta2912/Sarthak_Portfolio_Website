import 'dart:js_interop';

@JS('requestAnimationFrame')
external int _requestAnimationFrame(JSFunction callback);

@JS('cancelAnimationFrame')
external void _cancelAnimationFrame(int handle);

/// Drives the WebGL canvas straight from the browser's animation clock.
///
/// On web the ThreeJS widget normally schedules a Flutter `Ticker`, which in
/// turn schedules a full Flutter frame every vsync. The scene is a separate
/// DOM canvas, so it can repaint independently: this keeps the WebGL loop at
/// the display refresh rate while Flutter stays idle when nothing in the UI
/// changed. That removes several milliseconds of frame-pipeline work per
/// frame on 120–165 Hz displays.
class SceneLoop {
  SceneLoop(this.onFrame);

  static const bool supported = true;

  final void Function(double dt) onFrame;

  final Stopwatch _clock = Stopwatch();
  JSFunction? _callback;
  int? _handle;
  bool _running = false;
  double _lastSeconds = 0;

  void start() {
    if (_running) return;
    _running = true;
    _clock
      ..reset()
      ..start();
    _lastSeconds = 0;
    final callback = _callback ??= _tick.toJS;
    _handle = _requestAnimationFrame(callback);
  }

  void _tick(JSAny? _) {
    if (!_running) return;
    final seconds = _clock.elapsedMicroseconds / 1000000;
    final dt = seconds - _lastSeconds;
    _lastSeconds = seconds;
    try {
      if (dt > 0) onFrame(dt.clamp(0.0, 0.1));
    } catch (_) {
      // A bad frame must never stop the loop or the canvas freezes.
    }
    final callback = _callback;
    if (callback != null) {
      _handle = _requestAnimationFrame(callback);
    }
  }

  void stop() {
    _running = false;
    final handle = _handle;
    if (handle != null) {
      _cancelAnimationFrame(handle);
      _handle = null;
    }
    _clock.stop();
  }

  void dispose() {
    stop();
    _callback = null;
  }
}
