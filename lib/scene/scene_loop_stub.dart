/// Non-web fallback. The ThreeJS engine keeps its own Flutter ticker there.
class SceneLoop {
  SceneLoop(this.onFrame);

  static const bool supported = false;

  final void Function(double dt) onFrame;

  void start() {}

  void stop() {}

  void dispose() {}
}
