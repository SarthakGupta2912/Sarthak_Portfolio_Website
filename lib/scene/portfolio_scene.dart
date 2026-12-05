import 'dart:async';

import 'package:flutter/material.dart';
import 'package:three_js/three_js.dart' as three;

import '../core/palette.dart';
import '../core/portfolio_controller.dart';
import '../core/quality.dart';
import 'portfolio_world.dart';
import 'text_particles.dart';

/// Owns the ThreeJS renderer. The widget stays mounted while the tab is
/// visible; the ticker is stopped when the tab hides or offline mode is on.
class PortfolioScene extends StatefulWidget {
  const PortfolioScene({super.key, required this.controller});

  final PortfolioController controller;

  @override
  State<PortfolioScene> createState() => _PortfolioSceneState();
}

class _PortfolioSceneState extends State<PortfolioScene>
    with WidgetsBindingObserver {
  late final three.ThreeJS _engine;
  PortfolioWorld? _world;
  Timer? _watchdog;
  bool _ready = false;
  bool _paused = false;
  bool _hidden = false;
  QualityTier _appliedTier = QualityTier.low;
  bool _appliedOffline = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final profile = widget.controller.profile;
    _appliedTier = profile.tier;
    _appliedOffline = widget.controller.offline;
    _engine = three.ThreeJS(
      settings: three.Settings(
        antialias: profile.antialias,
        clearColor: Palette.sceneBackground,
        alpha: false,
        enableShadowMap: false,
        stencil: false,
        screenResolution: profile.dpr,
      ),
      setup: _setup,
      onSetupComplete: _onSetupComplete,
      loadingWidget: const SizedBox.shrink(),
    );
    widget.controller.addListener(_onControllerChanged);
    _watchdog = Timer(const Duration(seconds: 8), () {
      if (!_ready && mounted) {
        widget.controller.markSceneFailed();
      }
    });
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
    _engine.addAnimationEvent(_onFrame);
  }

  void _onFrame(double dt) {
    widget.controller.onFrameStats(dt);
    _world?.update(dt);
  }

  void _onSetupComplete() {
    _ready = true;
    _watchdog?.cancel();
    _watchdog = null;
    if (mounted) {
      widget.controller.markSceneReady();
      _syncPause(force: true);
    }
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final controller = widget.controller;
    if (controller.tier != _appliedTier) {
      _appliedTier = controller.tier;
      final profile = controller.profile;
      _world?.applyProfile(profile);
      _engine.setResolution(profile.dpr);
      final renderer = _engine.renderer;
      if (renderer != null && _ready) {
        renderer.setPixelRatio(profile.dpr);
        renderer.setSize(_engine.width, _engine.height, false);
      }
    }
    if (controller.offline != _appliedOffline) {
      _appliedOffline = controller.offline;
      _syncPause();
    }
  }

  void _syncPause({bool force = false}) {
    if (!_ready) return;
    final shouldPause = _hidden || widget.controller.offline;
    if (!force && shouldPause == _paused) return;
    _paused = shouldPause;
    _engine.pause = shouldPause;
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
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(child: _engine.build()),
    );
  }
}
