import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../content/content.dart';
import '../../core/palette.dart';
import '../section_frame.dart';

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gutter = contentGutter(width);
        final twoUp = width >= 900;
        final gap = 14.0;
        final columnWidth = twoUp
            ? (width - gutter * 2 - gap) / 2
            : width - gutter * 2;
        final titleSize = width >= 1000
            ? 54.0
            : (width >= 640 ? 44.0 : (width >= 240 ? 34.0 : 26.0));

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
                const SectionLabel(index: 3, label: 'Arsenal'),
                const SizedBox(height: 28),
                Text(
                  'The stack behind the signal.',
                  style: Type.display(size: titleSize, tracking: -0.035),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    'Four orbits: product engineering, AI, game development '
                    'and the fundamentals underneath.',
                    style: Type.body(size: 14, height: 1.65),
                  ),
                ),
                const SizedBox(height: 38),
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (
                      var i = 0;
                      i < PortfolioContent.skillGroups.length;
                      i++
                    )
                      SizedBox(
                        width: columnWidth,
                        child: _SkillCard(
                          index: i,
                          group: PortfolioContent.skillGroups[i],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Container(width: 26, height: 1, color: Palette.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'TOOLS FOLLOW THE PROBLEM — NOT THE OTHER WAY AROUND',
                        style: Type.mono(size: 7.5, color: Palette.faint),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SkillCard extends StatefulWidget {
  const _SkillCard({required this.index, required this.group});

  final int index;
  final SkillGroup group;

  @override
  State<_SkillCard> createState() => _SkillCardState();
}

class _SkillCardState extends State<_SkillCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.index.isEven ? Palette.accent : Palette.ink;
    return MouseRegion(
      cursor: SystemMouseCursors.none,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
        decoration: BoxDecoration(
          color: _hovered
              ? Color.lerp(Palette.surface, Palette.accent, 0.06)
              : Palette.surface.withValues(alpha: 0.94),
          border: Border.all(
            color: _hovered
                ? Palette.accent.withValues(alpha: 0.5)
                : Palette.line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _OrbitGlyph(
                  seed: widget.index,
                  color: accent,
                  active: _hovered,
                ),
                const Spacer(),
                Text(
                  (widget.index + 1).toString().padLeft(2, '0'),
                  style: Type.mono(size: 9, color: Palette.faint),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              widget.group.title,
              style: Type.display(size: 24, tracking: -0.025),
            ),
            const SizedBox(height: 16),
            for (final item in widget.group.items)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Palette.line)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: accent.withValues(
                            alpha: _hovered ? 0.9 : 0.45,
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: Type.body(
                          size: 13,
                          color: Palette.muted,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrbitGlyph extends StatelessWidget {
  const _OrbitGlyph({
    required this.seed,
    required this.color,
    required this.active,
  });

  final int seed;
  final Color color;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 54,
      child: CustomPaint(
        painter: _OrbitPainter(seed: seed, color: color, active: active),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({
    required this.seed,
    required this.color,
    required this.active,
  });

  final int seed;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.46;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var i = 0; i < 3; i++) {
      final radius = maxRadius * (0.42 + i * 0.29);
      final rect = Rect.fromCircle(
        center: center + Offset(0, math.sin(seed + i) * 2),
        radius: radius,
      );
      stroke.color = (i == seed % 3 ? color : Palette.ink).withValues(
        alpha: active ? 0.55 : 0.22,
      );
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(seed * 0.5 + i * 0.8);
      canvas.translate(-center.dx, -center.dy);
      canvas.drawOval(rect, stroke);
      canvas.restore();
    }

    final dot = Paint()..color = color.withValues(alpha: active ? 1 : 0.7);
    final angle = seed * 1.6 + 0.5;
    canvas.drawCircle(
      center +
          Offset(
            math.cos(angle) * maxRadius * 0.7,
            math.sin(angle) * maxRadius * 0.4,
          ),
      2.2,
      dot,
    );
    canvas.drawCircle(center, 1.4, dot);
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) =>
      oldDelegate.active != active || oldDelegate.seed != seed;
}
