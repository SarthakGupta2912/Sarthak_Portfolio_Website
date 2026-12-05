import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/palette.dart';

class CursorLayer extends StatelessWidget {
  const CursorLayer({
    super.key,
    required this.position,
    required this.visible,
  });

  final ValueListenable<Offset> position;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: position,
          builder: (context, _) => CustomPaint(
            painter: _CursorPainter(position.value),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _CursorPainter extends CustomPainter {
  const _CursorPainter(this.position);

  final Offset position;

  @override
  void paint(Canvas canvas, Size size) {
    final halo = Paint()
      ..color = Palette.accent.withValues(alpha: 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(position, 14, halo);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Palette.accent.withValues(alpha: 0.72);
    canvas.drawCircle(position, 12, ring);

    final dot = Paint()..color = Palette.ink;
    canvas.drawCircle(position, 2.2, dot);

    final tick = Paint()
      ..strokeWidth = 1
      ..color = Palette.accent.withValues(alpha: 0.45);
    for (var i = 0; i < 4; i++) {
      final angle = i * 3.1415926535 / 2;
      final inner = position + Offset.fromDirection(angle, 16);
      final outer = position + Offset.fromDirection(angle, 21);
      canvas.drawLine(inner, outer, tick);
    }
  }

  @override
  bool shouldRepaint(_CursorPainter oldDelegate) =>
      oldDelegate.position != position;
}
