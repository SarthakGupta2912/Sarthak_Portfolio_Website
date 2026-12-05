import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/palette.dart';

/// A designed 2D poster used behind the canvas while it boots, and as the
/// permanent fallback when WebGL is unavailable or offline mode is on.
class PosterBackdrop extends StatelessWidget {
  const PosterBackdrop({super.key, this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PosterPainter(active: active),
      isComplex: true,
      willChange: false,
      child: const SizedBox.expand(),
    );
  }
}

class _PosterPainter extends CustomPainter {
  const _PosterPainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = Palette.background);

    final glowCenter = Offset(size.width * 0.66, size.height * 0.36);
    final glowRadius = math.max(size.width, size.height) * 0.62;
    canvas.drawCircle(
      glowCenter,
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Palette.accent.withValues(alpha: active ? 0.11 : 0.06),
            Palette.accent.withValues(alpha: 0.02),
            Colors.transparent,
          ],
          stops: const [0.0, 0.42, 1.0],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius)),
    );

    final horizon = size.height * 0.58;
    final vanish = Offset(size.width * 0.58, horizon);
    final linePaint = Paint()
      ..color = Palette.ink.withValues(alpha: 0.055)
      ..strokeWidth = 1;

    for (var i = 0; i <= 16; i++) {
      final x = size.width * (i / 16);
      canvas.drawLine(
        Offset(x, size.height + 40),
        vanish,
        linePaint,
      );
    }

    var y = horizon;
    var step = 6.0;
    while (y < size.height + 40) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        linePaint,
      );
      y += step;
      step *= 1.32;
    }

    final random = math.Random(9);
    final dotPaint = Paint();
    for (var i = 0; i < 110; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final r = random.nextDouble() * 1.5 + 0.3;
      dotPaint.color = (i % 9 == 0 ? Palette.accent : Palette.ink)
          .withValues(alpha: 0.06 + random.nextDouble() * 0.22);
      canvas.drawCircle(Offset(x, y), r, dotPaint);
    }

    if (active) {
      final center = Offset(size.width * 0.64, size.height * 0.38);
      final radius = math.min(size.width, size.height) * 0.26;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Palette.accent.withValues(alpha: 0.16),
      );
      canvas.drawCircle(
        center,
        radius * 0.62,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Palette.ink.withValues(alpha: 0.08),
      );
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 0.9,
          colors: [
            Colors.transparent,
            Palette.background.withValues(alpha: 0.72),
          ],
          stops: const [0.55, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_PosterPainter oldDelegate) => oldDelegate.active != active;
}
