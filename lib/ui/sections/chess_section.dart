import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../content/content.dart';
import '../../core/palette.dart';
import '../section_frame.dart';

class ChessSection extends StatelessWidget {
  const ChessSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gutter = contentGutter(width);
        final wide = width >= 900;
        final titleSize = wide
            ? 58.0
            : (width >= 640 ? 46.0 : (width >= 240 ? 36.0 : 26.0));

        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel(index: 4, label: 'Endgame'),
            const SizedBox(height: 30),
            Text(
              PortfolioContent.chess.title,
              style: Type.display(size: titleSize, tracking: -0.04),
            ),
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Text(
                PortfolioContent.chess.body,
                style: Type.body(size: wide ? 16 : 14.5, height: 1.75),
              ),
            ),
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 470),
              child: Text(
                PortfolioContent.chess.aside,
                style: Type.body(
                  size: 13.5,
                  color: Palette.ink.withValues(alpha: 0.72),
                  height: 1.7,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in PortfolioContent.chess.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Palette.line),
                    ),
                    child: Text(
                      tag,
                      style: Type.label(
                        size: 7.5,
                        color: Palette.muted,
                        tracking: 1.6,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );

        final visual = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _BoardGlyph(),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(width: 20, height: 1, color: Palette.accent),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'POSITION BEFORE MOVES',
                    style: Type.mono(size: 8, color: Palette.faint),
                  ),
                ),
              ],
            ),
          ],
        );

        return ContentScrim(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              contentTop(width),
              gutter,
              110,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (width < 320) ...[
                  Text(
                    'INTERLUDE / 04',
                    style: Type.mono(size: 8, color: Palette.faint),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'A QUIET BOARD',
                    style: Type.mono(size: 8, color: Palette.faint),
                  ),
                ] else
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'INTERLUDE / 04',
                          style: Type.mono(size: 8, color: Palette.faint),
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          'A QUIET BOARD',
                          textAlign: TextAlign.right,
                          style: Type.mono(size: 8, color: Palette.faint),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 34),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: copy),
                      const SizedBox(width: 64),
                      Expanded(flex: 4, child: visual),
                    ],
                  )
                else ...[
                  copy,
                  const SizedBox(height: 42),
                  visual,
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BoardGlyph extends StatelessWidget {
  const _BoardGlyph();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(painter: _BoardPainter(phase: 0.36)),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final origin = Offset((size.width - side) / 2, (size.height - side) / 2);
    final cell = side / 8;
    final glow = (math.sin(phase * math.pi * 2) + 1) / 2;

    for (var row = 0; row < 8; row++) {
      for (var col = 0; col < 8; col++) {
        final light = (row + col).isEven;
        final rect = Rect.fromLTWH(
          origin.dx + col * cell,
          origin.dy + row * cell,
          cell,
          cell,
        );
        final base = light
            ? Palette.ink.withValues(alpha: 0.055)
            : Palette.background;
        canvas.drawRect(rect, Paint()..color = base);
        canvas.drawRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.6
            ..color = Palette.line.withValues(alpha: 0.65),
        );
      }
    }

    final highlight = Rect.fromLTWH(
      origin.dx + 4 * cell,
      origin.dy + 3 * cell,
      cell,
      cell,
    );
    canvas.drawRect(
      highlight,
      Paint()..color = Palette.accent.withValues(alpha: 0.16 + glow * 0.12),
    );
    canvas.drawRect(
      highlight,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Palette.accent.withValues(alpha: 0.7),
    );

    final target = Offset(origin.dx + 5.5 * cell, origin.dy + 4.5 * cell);
    final marker = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Palette.accent.withValues(alpha: 0.6);
    canvas.drawCircle(target, cell * 0.22, marker);
    canvas.drawLine(
      target - Offset(cell * 0.5, 0),
      target + Offset(cell * 0.5, 0),
      marker,
    );
    canvas.drawLine(
      target - Offset(0, cell * 0.5),
      target + Offset(0, cell * 0.5),
      marker,
    );

    canvas.drawRect(
      Rect.fromLTWH(origin.dx, origin.dy, side, side),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Palette.ink.withValues(alpha: 0.22),
    );

    TextPainter(
        text: TextSpan(
          text: 'E4',
          style: Type.mono(size: 8, color: Palette.muted, tracking: 1.6),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(origin.dx, origin.dy + side + 10));
  }

  @override
  bool shouldRepaint(_BoardPainter oldDelegate) => oldDelegate.phase != phase;
}
