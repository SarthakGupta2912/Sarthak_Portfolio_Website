import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:three_js/three_js.dart' as three;

/// Samples the hero word into a point cloud using Flutter's own text engine.
/// This keeps the particle name crisp and locally rendered — no textures and
/// no network requests. Falls back to an abstract constellation if the
/// platform cannot rasterise text.
Future<List<three.Vector3>> sampleHeroWord(
  String word, {
  double width = 11,
}) async {
  final sampled = await _sample(word, width);
  if (sampled.length >= 120) return sampled;
  return _constellation(width);
}

Future<List<three.Vector3>> _sample(String word, double width) async {
  const imageWidth = 2400;
  const fontSize = 300.0;
  const imageHeight = 430;
  try {
    await _loadFont();
    final builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: ui.TextAlign.center,
        fontFamily: 'HeroDisplay',
        fontSize: fontSize,
        fontWeight: ui.FontWeight.w700,
        maxLines: 1,
      ),
    )
      ..pushStyle(
        ui.TextStyle(
          color: const ui.Color(0xFFFFFFFF),
          fontFamily: 'HeroDisplay',
          fontSize: fontSize,
          fontWeight: ui.FontWeight.w700,
          letterSpacing: -fontSize * 0.045,
        ),
      )
      ..addText(word);

    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(width: imageWidth.toDouble()));

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final offset = ui.Offset(
      0,
      (imageHeight - paragraph.height) / 2,
    );
    canvas.drawParagraph(paragraph, offset);

    final picture = recorder.endRecording();
    final image = await picture.toImage(imageWidth, imageHeight);
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    if (data == null) return const [];

    final bytes = data.buffer.asUint8List();
    final points = <three.Vector3>[];
    final random = math.Random(17);
    final intrinsic = paragraph.maxIntrinsicWidth;
    final scale = width / (intrinsic > 1 ? intrinsic : imageWidth);
    const step = 5;
    for (var y = 0; y < imageHeight; y += step) {
      for (var x = 0; x < imageWidth; x += step) {
        final alpha = bytes[(y * imageWidth + x) * 4 + 3];
        if (alpha < 90) continue;
        final px = (x - imageWidth / 2) * scale;
        final py = -(y - imageHeight / 2) * scale;
        points.add(three.Vector3(
          px + (random.nextDouble() - 0.5) * 0.018,
          py + (random.nextDouble() - 0.5) * 0.018,
          (random.nextDouble() - 0.5) * 0.7,
        ));
      }
    }
    points.shuffle(math.Random(29));
    return points;
  } catch (_) {
    return const [];
  }
}

Future<void> _loadFont() {
  _fontLoad ??= () async {
    try {
      final loader = FontLoader('HeroDisplay')
        ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
      await loader.load();
    } catch (_) {
      // The platform fallback font still produces usable glyphs.
    }
  }();
  return _fontLoad!;
}

Future<void>? _fontLoad;

List<three.Vector3> _constellation(double width) {
  final random = math.Random(41);
  final points = <three.Vector3>[];
  const count = 2400;
  for (var i = 0; i < count; i++) {
    final t = i / count;
    final x = (t * 2 - 1) * width * 0.46;
    final y = math.sin(t * math.pi * 5.2) * 0.55 +
        math.sin(t * math.pi * 13) * 0.12;
    points.add(three.Vector3(
      x + (random.nextDouble() - 0.5) * 0.12,
      y + (random.nextDouble() - 0.5) * 0.5,
      (random.nextDouble() - 0.5) * 1.4,
    ));
  }
  return points;
}
