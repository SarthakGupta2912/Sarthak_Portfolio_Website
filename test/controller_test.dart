import 'package:flutter_test/flutter_test.dart';
import 'package:sarthak_portfolio/core/portfolio_controller.dart';
import 'package:sarthak_portfolio/core/quality.dart';

void main() {
  test('switches to the lite edition when LOW cannot hold a frame rate', () {
    String? reason;
    final controller =
        PortfolioController(
            tier: QualityTier.low,
            reduceMotion: false,
            autoLite: true,
            onLite: (value) => reason = value,
          )
          ..markSceneReady()
          ..completeBoot();
    addTearDown(controller.dispose);

    // Twelve simulated seconds at 20 fps after every quality step is applied.
    for (var i = 0; i < 240; i++) {
      controller.onFrameStats(0.05);
    }

    expect(reason, 'slow');
  });

  test('keeps the scene when the frame rate is healthy', () {
    String? reason;
    final controller =
        PortfolioController(
            tier: QualityTier.high,
            reduceMotion: false,
            autoLite: true,
            onLite: (value) => reason = value,
          )
          ..markSceneReady()
          ..completeBoot();
    addTearDown(controller.dispose);

    for (var i = 0; i < 240; i++) {
      controller.onFrameStats(1 / 60);
    }

    expect(reason, isNull);
    expect(controller.tier, QualityTier.high);
  });
}
