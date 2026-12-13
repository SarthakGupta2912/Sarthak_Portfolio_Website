import 'package:flutter_test/flutter_test.dart';
import 'package:sarthak_portfolio/core/quality.dart';

void main() {
  group('sceneScaleFor sharpness', () {
    test('phone at DPR 3 renders at 2x CSS, not upscaled from below 1x', () {
      final low = QualityTier.low.profile;
      final scale = low.sceneScaleFor(width: 390, height: 844, devicePixelRatio: 3);
      // 390x844 CSS at scale 2 = 780x1688 backing (fits the 1.6MP budget).
      expect(scale, 2.0);
      expect(390 * scale * 844 * scale, lessThanOrEqualTo(1600000));
    });

    test('retina desktop tracks native DPR within budget', () {
      final high = QualityTier.high.profile;
      expect(
        high.sceneScaleFor(width: 1440, height: 900, devicePixelRatio: 2),
        closeTo(1.8, 0.01), // budget-capped: sqrt(4.2MP / 1.296MP)
      );
      expect(
        high.sceneScaleFor(width: 1920, height: 1080, devicePixelRatio: 1),
        1.0, // exact native at DPR 1
      );
    });

    test('pixel budget always respected', () {
      for (final tier in QualityTier.values) {
        final p = tier.profile;
        for (final size in [(800.0, 600.0), (1920.0, 1080.0), (390.0, 844.0)]) {
          final s = p.sceneScaleFor(
            width: size.$1,
            height: size.$2,
            devicePixelRatio: 3,
          );
          expect(size.$1 * s * size.$2 * s, lessThanOrEqualTo(p.maxScenePixels),
              reason: '$tier at $size scale $s');
        }
      }
    });
  });
}
