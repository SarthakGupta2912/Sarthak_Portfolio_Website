import 'package:flutter/material.dart';

import '../../content/content.dart';
import '../../core/palette.dart';
import '../section_frame.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < 760;
        final fontSize = width >= 1320
            ? 58.0
            : width >= 1080
                ? 54.0
                : width >= 820
                    ? 46.0
                    : width >= 520
                        ? 36.0
                        : 30.0;
        final gutter = contentGutter(width);

        return ContentScrim(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.height),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                contentTop(width),
                gutter,
                34,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SectionLabel(index: 0, label: 'Signal'),
                      const Spacer(),
                      Text(
                        'PORTFOLIO / 2026',
                        style: Type.mono(size: 8, color: Palette.faint),
                      ),
                    ],
                  ),
                  SizedBox(height: viewport.height >= 760 ? 52 : 34),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _AvailabilityLine(location: PortfolioContent.profile.location),
                            const SizedBox(height: 22),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 820),
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(text: PortfolioContent.profile.headlineLead),
                                    TextSpan(
                                      text: PortfolioContent.profile.headlineStrong,
                                      style: const TextStyle(
                                        color: Palette.ink,
                                      ),
                                    ),
                                    const TextSpan(text: ', '),
                                    TextSpan(
                                      text: PortfolioContent.profile.headlineAccent,
                                      style: const TextStyle(
                                        color: Palette.accent,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' and ${PortfolioContent.profile.headlineTail}',
                                    ),
                                  ],
                                ),
                                style: Type.display(
                                  size: fontSize,
                                  height: 1.02,
                                  tracking: -0.04,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 460),
                              child: Text(
                                PortfolioContent.profile.availability,
                                style: Type.body(
                                  size: compact ? 14 : 15.5,
                                  color: Palette.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 44),
                        Expanded(
                          flex: 2,
                          child: Align(
                            alignment: Alignment.bottomRight,
                            child: _PortraitCard(
                              available: viewport.height > 660,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: viewport.height >= 760 ? 40 : 28),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GhostButton(
                        key: const Key('hero-explore'),
                        label: 'Enter the signal',
                        icon: '↓',
                        filled: true,
                        onTap: onExplore,
                        semanticLabel: 'Continue to the profile station',
                      ),
                      Text(
                        PortfolioContent.profile.stack,
                        style: Type.mono(size: 9, color: Palette.faint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Container(height: 1, color: Palette.line),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'SCROLL, DRAG OR USE THE ARROW KEYS',
                          style: Type.label(size: 8, color: Palette.muted),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '01 / 06',
                        style: Type.mono(size: 9, color: Palette.accent),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AvailabilityLine extends StatelessWidget {
  const _AvailabilityLine({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PulseDot(color: Palette.accent),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            'AVAILABLE FOR WORK  ·  $location',
            style: Type.label(size: 8.5, color: Palette.ink, tracking: 1.9),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _PulseDot extends StatelessWidget {
  const _PulseDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12,
      height: 12,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 9,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}

class _PortraitCard extends StatelessWidget {
  const _PortraitCard({required this.available});

  final bool available;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 196,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Palette.background.withValues(alpha: 0.6),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.86,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColorFiltered(
                  colorFilter: const ColorFilter.matrix(<double>[
                    0.24, 0.5, 0.2, 0, 0, //
                    0.24, 0.5, 0.2, 0, 0, //
                    0.24, 0.5, 0.2, 0, 0, //
                    0, 0, 0, 1, 0,
                  ]),
                  child: Image.asset(
                    'assets/hero_portrait.webp',
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(
                      color: Palette.surface,
                      child: Center(
                        child: Text(
                          'SG',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: Palette.faint,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Palette.background.withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(width: 18, height: 1, color: Palette.accent),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          if (available)
            Text(
              'SOFTWARE ENGINEER',
              style: Type.label(size: 7.5, color: Palette.muted, tracking: 1.6),
            ),
          const SizedBox(height: 3),
          Text(
            'FLUTTER / AI / UNITY',
            style: Type.mono(size: 7.5, color: Palette.faint, tracking: 1.1),
          ),
        ],
      ),
    );
  }
}
