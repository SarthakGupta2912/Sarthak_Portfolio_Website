import 'package:flutter/material.dart';

import '../../content/content.dart';
import '../../core/palette.dart';
import '../links.dart';
import '../section_frame.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 1000;
        final gutter = contentGutter(width);
        final titleSize = wide
            ? 54.0
            : (width >= 640 ? 44.0 : (width >= 240 ? 34.0 : 26.0));

        final intro = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel(index: 1, label: 'Profile'),
            const SizedBox(height: 28),
            Text(
              PortfolioContent.about.title,
              style: Type.display(size: titleSize, tracking: -0.035),
            ),
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Text(
                PortfolioContent.about.body,
                style: Type.body(
                  size: wide ? 16 : 14.5,
                  color: Palette.muted,
                  height: 1.7,
                ),
              ),
            ),
            const SizedBox(height: 34),
            const _NotesList(),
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
                Text(
                  'PROFILE / EXPERIENCE',
                  style: Type.mono(size: 8, color: Palette.faint),
                ),
                const SizedBox(height: 34),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: intro),
                      const SizedBox(width: 56),
                      Expanded(flex: 6, child: const _ExperienceColumn()),
                    ],
                  )
                else ...[
                  intro,
                  const SizedBox(height: 52),
                  const _ExperienceColumn(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotesList extends StatelessWidget {
  const _NotesList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < PortfolioContent.about.notes.length; i++)
          HairlineRow(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 26,
                  child: Text(
                    (i + 1).toString().padLeft(2, '0'),
                    style: Type.mono(size: 8.5, color: Palette.accent),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NoteText(note: PortfolioContent.about.notes[i]),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NoteText extends StatelessWidget {
  const _NoteText({required this.note});

  final AboutNote note;

  @override
  Widget build(BuildContext context) {
    final style = Type.body(size: 13, height: 1.55);
    final linkLabel = note.linkLabel;
    final linkUrl = note.linkUrl;
    if (linkLabel == null || linkUrl == null) {
      return Text(note.text, style: style);
    }
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: note.text),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => openExternal(linkUrl),
                child: Text(
                  linkLabel,
                  style: style.copyWith(
                    color: Palette.ink,
                    decoration: TextDecoration.underline,
                    decorationColor: Palette.faint,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExperienceColumn extends StatelessWidget {
  const _ExperienceColumn();

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 240;
    final count = Text(
      '03 ENTRIES',
      style: Type.mono(size: 8, color: Palette.faint),
      textAlign: TextAlign.right,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (compact) ...[
          Text('EXPERIENCE', style: Type.label(size: 8.5, color: Palette.ink)),
          const SizedBox(height: 4),
          count,
        ] else
          Row(
            children: [
              Text(
                'EXPERIENCE',
                style: Type.label(size: 8.5, color: Palette.ink),
              ),
              const Spacer(),
              count,
            ],
          ),
        const SizedBox(height: 10),
        Container(height: 1, color: Palette.accent.withValues(alpha: 0.55)),
        const SizedBox(height: 4),
        for (final entry in PortfolioContent.experience)
          _ExperienceRow(entry: entry),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Badge(label: '${PortfolioContent.profile.location} · Remote'),
          ],
        ),
      ],
    );
  }
}

class _ExperienceRow extends StatelessWidget {
  const _ExperienceRow({required this.entry});

  final ExperienceEntry entry;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 240;
    final role = Text(
      entry.role,
      style: Type.body(
        size: compact ? 14 : 16,
        color: Palette.ink,
        weight: FontWeight.w600,
        height: 1.3,
      ),
    );
    final period = Text(
      entry.period.toUpperCase(),
      style: Type.mono(size: 8, color: Palette.muted, tracking: 1.1),
      textAlign: compact ? TextAlign.left : TextAlign.right,
    );
    return HairlineRow(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (compact) ...[
            role,
            const SizedBox(height: 4),
            period,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: role),
                const SizedBox(width: 14),
                period,
              ],
            ),
          const SizedBox(height: 4),
          Text(
            entry.company,
            style: Type.label(size: 8.5, color: Palette.accent, tracking: 1.5),
          ),
          const SizedBox(height: 13),
          for (final point in entry.points)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(width: 8, height: 1, color: Palette.faint),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      point,
                      style: Type.body(size: 12.5, height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Palette.accent.withValues(alpha: 0.06),
        border: Border.all(color: Palette.accent.withValues(alpha: 0.24)),
      ),
      child: Text(
        label.toUpperCase(),
        style: Type.label(size: 7.5, color: Palette.accent, tracking: 1.4),
      ),
    );
  }
}
