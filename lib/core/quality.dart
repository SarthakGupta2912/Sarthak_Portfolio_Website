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
            dpr: 2,
            antialias: true,
            heroPoints: 2100,
            accentPoints: 320,
            dustPoints: 3580,
          ),
        QualityTier.medium => const QualityProfile(
            tier: QualityTier.medium,
            particles: 3000,
            dpr: 1.5,
            antialias: false,
            heroPoints: 1050,
            accentPoints: 160,
            dustPoints: 1790,
          ),
        QualityTier.low => const QualityProfile(
            tier: QualityTier.low,
            particles: 1200,
            dpr: 1,
            antialias: false,
            heroPoints: 420,
            accentPoints: 70,
            dustPoints: 710,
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
    required this.dpr,
    required this.antialias,
    required this.heroPoints,
    required this.accentPoints,
    required this.dustPoints,
  });

  final QualityTier tier;
  final int particles;
  final double dpr;
  final bool antialias;
  final int heroPoints;
  final int accentPoints;
  final int dustPoints;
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
