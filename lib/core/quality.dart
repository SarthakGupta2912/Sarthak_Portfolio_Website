import 'dart:math' as math;

import 'quality_probe_stub.dart'
    if (dart.library.js_interop) 'quality_probe_web.dart' as probe;

enum QualityTier { high, medium, low }

extension QualityTierInfo on QualityTier {
  String get label => switch (this) {
        QualityTier.high => 'HIGH',
        QualityTier.medium => 'MEDIUM',
        QualityTier.low => 'LOW',
      };

  QualityProfile get profile => switch (this) {
        QualityTier.high => const QualityProfile(
            tier: QualityTier.high,
            particles: 6000,
            maxScale: 2,
            antialias: false,
            heroPoints: 2100,
            accentPoints: 320,
            dustPoints: 3580,
            maxScenePixels: 4200000,
          ),
        QualityTier.medium => const QualityProfile(
            tier: QualityTier.medium,
            particles: 3000,
            maxScale: 2,
            antialias: false,
            heroPoints: 1050,
            accentPoints: 160,
            dustPoints: 1790,
            maxScenePixels: 2600000,
          ),
        QualityTier.low => const QualityProfile(
            tier: QualityTier.low,
            particles: 1200,
            maxScale: 2,
            antialias: false,
            heroPoints: 420,
            accentPoints: 70,
            dustPoints: 710,
            // Phones have small CSS viewports, so even a full DPR-2
            // framebuffer (390x844 CSS -> 780x1688) fits this budget.
            maxScenePixels: 1600000,
          ),
      };

  QualityTier? get next => switch (this) {
        QualityTier.high => QualityTier.medium,
        QualityTier.medium => QualityTier.low,
        QualityTier.low => null,
      };
}

class QualityProfile {
  const QualityProfile({
    required this.tier,
    required this.particles,
    required this.maxScale,
    required this.antialias,
    required this.heroPoints,
    required this.accentPoints,
    required this.dustPoints,
    required this.maxScenePixels,
  });

  final QualityTier tier;
  final int particles;

  /// Upper bound for the WebGL render scale relative to CSS pixels. The
  /// framebuffer tracks the display's device pixel ratio (capped by
  /// [maxScenePixels]) so 3D objects stay sharp on high-DPI phones and
  /// Retina displays instead of being upscaled and blurred. The scene is
  /// mostly points and lines over a clear colour, so a DPR-matched
  /// framebuffer costs little fill; the FPS governor still steps the
  /// tier (and the pixel budget) down if a device struggles.
  final double maxScale;
  final bool antialias;
  final int heroPoints;
  final int accentPoints;
  final int dustPoints;

  /// Hard pixel budget for the scene framebuffer. Large windows scale down
  /// instead of allocating a 4K+ drawing buffer, which is the difference
  /// between a smooth scroll and a stuttering one on integrated graphics.
  final double maxScenePixels;

  double sceneScaleFor({
    required double width,
    required double height,
    required double devicePixelRatio,
  }) {
    if (width <= 0 || height <= 0) return maxScale;
    final byBudget = math.sqrt(maxScenePixels / (width * height));
    final native = devicePixelRatio.isFinite && devicePixelRatio > 0
        ? devicePixelRatio
        : 1.0;
    final scale = math.min(maxScale, math.min(native, byBudget)).clamp(0.4, 2.0);
    // Browsers report fractional ratios such as 0.99999998 after zoom; snap
    // to the exact native ratio when we are already (nearly) there so the
    // framebuffer does not lose a pixel edge.
    return (native - scale).abs() < 0.02 ? native : scale;
  }
}

class DeviceHints {
  const DeviceHints({
    this.cores = 8,
    this.memory = 8,
    this.mobile = false,
    this.webgl2 = true,
  });

  final int cores;
  final double memory;
  final bool mobile;
  final bool webgl2;
}

DeviceHints probeDevice() => probe.probeDevice();

/// Query flags make quality testable without editing code:
/// `?tier=low`, `?tier=medium`, `?tier=high`.
QualityTier? forcedTierFromUrl() {
  final raw = Uri.base.queryParameters['tier']?.toLowerCase();
  return switch (raw) {
    'low' => QualityTier.low,
    'medium' => QualityTier.medium,
    'high' => QualityTier.high,
    _ => null,
  };
}

QualityTier chooseTier(DeviceHints hints, {QualityTier? forced}) {
  if (forced != null) return forced;
  if (!hints.webgl2) return QualityTier.low;
  if (hints.mobile) return QualityTier.low;
  if (hints.cores <= 4 || hints.memory <= 4) return QualityTier.low;
  if (hints.cores <= 8 || hints.memory <= 8) return QualityTier.medium;
  return QualityTier.high;
}
