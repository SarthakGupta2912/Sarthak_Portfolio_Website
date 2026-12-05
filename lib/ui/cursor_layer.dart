import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/palette.dart';

const double _cursorSize = 48;

/// A small, self-contained accent cursor. Painting is confined to a 48 px
/// RepaintBoundary so pointer movement never dirties the page behind it.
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
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: position,
            builder: (context, child) {
              final point = position.value;
              // Translating a cached layer avoids re-laying out the stack on
              // every pointer sample; only the compositor offset changes.
              return Transform.translate(
                offset: Offset(
                  point.dx - _cursorSize / 2,
                  point.dy - _cursorSize / 2,
                ),
                child: child,
              );
            },
            child: const RepaintBoundary(
              child: SizedBox(
                width: _cursorSize,
                height: _cursorSize,
                child: CustomPaint(
                  painter: _CursorPainter(),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CursorPainter extends CustomPainter {
  const _CursorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    canvas.drawCircle(
      center,
      13,
      Paint()..color = Palette.accent.withValues(alpha: 0.12),
    );

    canvas.drawCircle(
      center,
      9.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Palette.accent.withValues(alpha: 0.75),
    );

    canvas.drawCircle(center, 1.9, Paint()..color = Palette.ink);

    final tick = Paint()
      ..strokeWidth = 1
      ..color = Palette.accent.withValues(alpha: 0.5);
    for (var i = 0; i < 4; i++) {
      final angle = i * 3.1415926535 / 2;
      canvas.drawLine(
        center + Offset.fromDirection(angle, 12.5),
        center + Offset.fromDirection(angle, 16.5),
        tick,
      );
    }
  }

  @override
  bool shouldRepaint(_CursorPainter oldDelegate) => false;
}
