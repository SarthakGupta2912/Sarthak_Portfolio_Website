import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'lite_mode.dart';
import 'quality.dart';

/// Owns the scroll position, the camera damping, quality state and the few
/// pieces of chrome state that need to survive rebuilds.
class PortfolioController extends ChangeNotifier {
  PortfolioController({
    required QualityTier tier,
    required this.reduceMotion,
    bool webglSupported = true,
    bool? autoLite,
    void Function(String reason)? onLite,
  }) : _tier = tier,
       _autoLite = autoLite ?? _defaultAutoLite(),
       _onLite = onLite ?? enterLiteMode {
    if (!webglSupported) {
      _sceneFailed = true;
      _sceneReady = true;
    }
  }

  static bool _defaultAutoLite() {
    if (kDebugMode) return false;
    final params = Uri.base.queryParameters;
    return params['tier'] == null &&
        params['debug'] != '1' &&
        params['lite'] != '1';
  }

  static const stationCount = 6;
  static const stationGaps = stationCount - 1;

  final bool reduceMotion;

  final bool _autoLite;
  final void Function(String reason) _onLite;

  QualityTier _tier;
  QualityTier get tier => _tier;
  QualityProfile get profile => _tier.profile;

  double _target = 0;
  double _smooth = 0;
  double get target => _target;
  double get progress => _smooth;

  int _station = 0;
  int get station => _station;

  /// -1..1 pointer position, used for parallax. Not listened to by widgets.
  double pointerX = 0;
  double pointerY = 0;

  bool _offline = false;
  bool get offline => _offline;

  bool _sceneReady = false;
  bool get sceneReady => _sceneReady;

  bool _sceneFailed = false;
  bool get sceneFailed => _sceneFailed;

  bool _bootComplete = false;
  bool get bootComplete => _bootComplete;

  bool _devOverlay = false;
  bool get devOverlay => _devOverlay;

  double _fps = 60;
  double get fps => _fps;
  double _slowFor = 0;
  double _slowAtLowFor = 0;
  bool _autoDowngraded = false;
  bool _liteRequested = false;

  double _renderScale = 1;
  double get renderScale => _renderScale;

  bool get devToolsAvailable =>
      kDebugMode || Uri.base.queryParameters['debug'] == '1';

  double get stationFraction {
    final p = _smooth * stationGaps;
    return (p - p.floorToDouble()).clamp(0.0, 1.0);
  }

  void setTargetProgress(double value) {
    final next = value.clamp(0.0, 1.0);
    if (next == _target) return;
    _target = next;
  }

  /// Called from the app's ticker. Frame-rate independent exponential damping.
  void tick(double dt) {
    if (dt <= 0) return;
    final clamped = math.min(dt, 0.1);
    final rate = reduceMotion ? 16.0 : 5.2;
    final factor = 1 - math.exp(-rate * clamped);
    _smooth += (_target - _smooth) * factor;
    if ((_target - _smooth).abs() < 0.00002) {
      _smooth = _target;
    }
    final nextStation = (_smooth * stationGaps).round().clamp(
      0,
      stationCount - 1,
    );
    if (nextStation != _station) {
      _station = nextStation;
      notifyListeners();
    }
  }

  void setPointer(double x, double y) {
    pointerX = x.clamp(-1.0, 1.0);
    pointerY = y.clamp(-1.0, 1.0);
  }

  /// Receives elapsed seconds between completed scene renders on web (and
  /// animation ticks on native platforms). Measuring completed renders avoids
  /// treating a fast requestAnimationFrame clock as a fast renderer.
  /// Receives animation ticks on native platforms.
  void onFrameStats(double dt) {
    if (dt <= 0 || dt > 1 || !dt.isFinite) return;
    _recordFrameStats(dt);
  }

  /// Receives elapsed seconds between completed scene renders on web.
  /// Measuring completed renders avoids treating a fast requestAnimationFrame
  /// clock as a fast renderer. Long render stalls count as stalls too.
  void onRenderStats(double dt) {
    if (dt <= 0 || !dt.isFinite) return;
    _recordFrameStats(dt.clamp(0.0, 5.0));
  }

  void _recordFrameStats(double dt) {
    final instant = 1 / dt;
    final response = 1 - math.exp(-dt / 0.25);
    _fps += (instant - _fps) * response;
    if (_offline || _sceneFailed || !_bootComplete || !_sceneReady) return;
    if (_fps < 45) {
      _slowFor += dt;
      if (_slowFor >= 2.0) {
        _slowFor = 0;
        final next = _tier.next;
        if (next != null) {
          _autoDowngraded = true;
          setTier(next);
        }
      }

      // Every quality step has already been applied. If the scene still cannot
      // hold a usable rate, stop painting it and hand the visitor the static
      // edition. This is the escape hatch for software WebGL (Brave with
      // hardware acceleration off) and for weak integrated GPUs.
      if (_tier == QualityTier.low && _fps < 35 && !pageIsHidden()) {
        _slowAtLowFor += dt;
        if (_slowAtLowFor >= 4.0 && !_liteRequested && _autoLite) {
          _liteRequested = true;
          _onLite('slow');
        }
      } else {
        _slowAtLowFor = 0;
      }
    } else {
      _slowFor = 0;
      _slowAtLowFor = 0;
    }
  }

  /// Reported by the renderer. Intentionally does not notify listeners; only
  /// the dev overlay reads it.
  void setRenderScale(double value) {
    _renderScale = value;
  }

  void setTier(QualityTier next) {
    if (next == _tier) return;
    _tier = next;
    notifyListeners();
  }

  bool get autoDowngraded => _autoDowngraded;

  void markSceneReady() {
    if (_sceneReady) return;
    _sceneReady = true;
    notifyListeners();
  }

  void markSceneFailed() {
    if (_sceneFailed) return;
    _sceneFailed = true;
    _sceneReady = true;
    notifyListeners();
  }

  void completeBoot() {
    if (_bootComplete) return;
    _bootComplete = true;
    notifyListeners();
  }

  void setOffline(bool value) {
    if (_offline == value) return;
    _offline = value;
    notifyListeners();
  }

  void toggleOffline() => setOffline(!_offline);

  void toggleDevOverlay() {
    if (!devToolsAvailable) return;
    _devOverlay = !_devOverlay;
    notifyListeners();
  }

  void setDevOverlay(bool value) {
    if (_devOverlay == value) return;
    _devOverlay = value;
    notifyListeners();
  }
}
