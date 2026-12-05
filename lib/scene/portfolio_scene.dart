import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_angle/flutter_angle.dart';
import 'package:three_js/three_js.dart' as three;

import '../core/palette.dart';
import '../core/portfolio_controller.dart';
import '../core/quality.dart';
import 'portfolio_world.dart';
import 'scene_loop.dart';
import 'text_particles.dart';

/// Owns the ThreeJS renderer. On web the scene is driven by a browser
/// animation-frame loop instead of a Flutter ticker, so the WebGL canvas can
/// keep animating while Flutter stays idle.
class PortfolioScene extends StatefulWidget {
  const PortfolioScene({super.key, required this.controller});

  final PortfolioController controller;

  @override
  State<PortfolioScene> createState() => _PortfolioSceneState();
}

class _PortfolioSceneState extends State<PortfolioScene>
    with WidgetsBindingObserver {
  late final three.ThreeJS _engine;
  late final SceneLoop _loop;
  PortfolioWorld? _world;
  Timer? _watchdog;
  bool _ready = false;
  bool _paused = false;
  bool _hidden = false;
  bool _frameInFlight = false;
  final Stopwatch _renderClock = Stopwatch()..start();
  int? _lastCompletedRenderMicros;
  QualityTier _appliedTier = QualityTier.low;
  bool _appliedOffline = false;
  double _appliedScale = -1;
  double _devicePixelRatio = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final profile = widget.controller.profile;
    _appliedTier = profile.tier;
    _appliedOffline = widget.controller.offline;
    _engine = three.ThreeJS(
      settings: three.Settings(
        antialias: false,
        powerPreference: three.PowerPreference.high,
        clearColor: Palette.sceneBackground,
        alpha: false,
        enableShadowMap: false,
        stencil: false,
        // Start conservatively; the exact render scale is applied as soon as
        // the real viewport size is known.
        screenResolution: profile.maxScale,
      ),
      setup: _setup,
      onSetupComplete: _onSetupComplete,
      loadingWidget: const SizedBox.shrink(),
    );
    _engine.windowResizeUpdate = (_) => _applyRenderScale(force: true);
    _loop = SceneLoop(_onLoopFrame);
    widget.controller.addListener(_onControllerChanged);
    _watchdog = Timer(const Duration(seconds: 8), () {
      if (!_ready && mounted) {
        widget.controller.markSceneFailed();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context);
    if (ratio == null || ratio <= 0) return;
    final changed = (ratio - _devicePixelRatio).abs() > 0.01;
    _devicePixelRatio = ratio;
    if (changed && _ready) unawaited(_applyRenderScale(force: true));
  }

  Future<void> _setup() async {
    _engine.camera = three.PerspectiveCamera(
      50,
      _engine.width / _engine.height,
      0.1,
      320,
    );
    _engine.scene = three.Scene()
      ..fog = three.Fog(Palette.sceneBackground, 14, 62);

    final word = await sampleHeroWord('SARTHAK');
    _world = PortfolioWorld(
      scene: _engine.scene,
      camera: _engine.camera as three.PerspectiveCamera,
      controller: widget.controller,
      profile: widget.controller.profile,
      heroWord: word,
    );
    _engine.addAnimationEvent(_onEngineFrame);
  }

  /// Used by the package ticker on non-web platforms.
  void _onEngineFrame(double dt) {
    widget.controller.onFrameStats(dt);
    _world?.update(dt);
  }

  /// Used by [SceneLoop] on web. Repaints the DOM canvas directly.
  void _onLoopFrame(double dt) {
    if (!mounted || _paused || _frameInFlight) return;
    final engine = _engine;
    final world = _world;
    final texture = engine.texture;
    if (world == null || texture == null) return;
    _frameInFlight = true;
    try {
      world.update(dt);
      engine
          .render(engine.scene, engine.camera, texture, dt)
          .catchError((Object _) {})
          .whenComplete(() {
            final completedAt = _renderClock.elapsedMicroseconds;
            final previousCompletion = _lastCompletedRenderMicros;
            _lastCompletedRenderMicros = completedAt;
            _frameInFlight = false;
            if (previousCompletion != null) {
              final renderInterval =
                  (completedAt - previousCompletion) / 1000000;
              widget.controller.onRenderStats(renderInterval);
            }
          });
    } catch (_) {
      _frameInFlight = false;
    }
  }

  void _onSetupComplete() {
    _ready = true;
    _watchdog?.cancel();
    _watchdog = null;
    if (mounted) {
      widget.controller.markSceneReady();
      unawaited(_applyRenderScale(force: true));
      if (SceneLoop.supported) {
        _engine.ticker?.stop();
      }
      _syncPause(force: true);
      // The initial build happened while the texture was still loading, so
      // swap in the HtmlElementView now that it exists.
      setState(() {});
    }
  }

  Future<void> _applyRenderScale({bool force = false}) async {
    if (!_ready) return;
    final texture = _engine.texture;
    final renderer = _engine.renderer;
    if (texture == null || renderer == null) return;
    final profile = widget.controller.profile;
    final width = _engine.width;
    final height = _engine.height;
    final scale = profile.sceneScaleFor(
      width: width,
      height: height,
      devicePixelRatio: _devicePixelRatio,
    );
    if (!force && (scale - _appliedScale).abs() < 0.01) return;
    _appliedScale = scale;
    widget.controller.setRenderScale(scale);
    _engine.setResolution(scale);
    // `renderer.setPixelRatio` only changes the GL viewport; the platform
    // view's canvas is owned by flutter_angle, so it has to be resized too.
    // Keeping both in sync avoids the scene being cropped when the scale is
    // anything other than 1.
    final resize = _engine.angle?.resize(
      texture,
      AngleOptions(width: width.round(), height: height.round(), dpr: scale),
    );
    renderer
      ..setPixelRatio(scale)
      ..setSize(width, height, false);
    await resize;
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final controller = widget.controller;
    if (controller.sceneFailed) {
      _loop.stop();
      _lastCompletedRenderMicros = null;
      return;
    }
    if (controller.tier != _appliedTier) {
      _appliedTier = controller.tier;
      _world?.applyProfile(controller.profile);
      _lastCompletedRenderMicros = null;
      unawaited(_applyRenderScale(force: true));
    }
    if (controller.offline != _appliedOffline) {
      _appliedOffline = controller.offline;
      _syncPause();
    }
  }

  void _syncPause({bool force = false}) {
    if (!_ready) return;
    final shouldPause =
        _hidden || widget.controller.offline || widget.controller.sceneFailed;
    if (!force && shouldPause == _paused) return;
    _paused = shouldPause;
    if (shouldPause) _lastCompletedRenderMicros = null;
    _engine.pause = shouldPause;
    if (SceneLoop.supported) {
      if (shouldPause) {
        _loop.stop();
      } else {
        _loop.start();
      }
      return;
    }
    final ticker = _engine.ticker;
    if (ticker == null) return;
    if (shouldPause) {
      if (ticker.isActive) ticker.stop();
    } else {
      if (!ticker.isActive) ticker.start();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _hidden = state != AppLifecycleState.resumed;
    _syncPause();
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    widget.controller.removeListener(_onControllerChanged);
    WidgetsBinding.instance.removeObserver(this);
    _loop.dispose();
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(child: IgnorePointer(child: _engine.build()));
  }
}
