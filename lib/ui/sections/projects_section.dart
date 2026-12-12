import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../content/content.dart';
import '../../core/palette.dart';
import '../links.dart';
// Deferred: the case-file overlay only opens on tap, so its code stays
// out of the first-load bundle until a card is tapped.
import '../project_detail.dart' deferred as project_detail_lib;
import '../section_frame.dart';

/// Loads the case-file overlay chunk on first tap, then opens it. The
/// load is a single small fetch; the tap simply waits for it.
Future<void> _openProjectDetail(BuildContext context, ProjectEntry project) async {
  await project_detail_lib.loadLibrary();
  if (!context.mounted) return;
  await project_detail_lib.showProjectDetail(context, project);
}

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gutter = contentGutter(width);
        final twoUp = width >= 1040;
        final gap = 16.0;
        final columnWidth = twoUp
            ? (width - gutter * 2 - gap) / 2
            : width - gutter * 2;
        final titleSize = width >= 1000
            ? 54.0
            : (width >= 640 ? 44.0 : (width >= 240 ? 34.0 : 26.0));

        Widget card(int index) => _ProjectCard(
          key: ValueKey(
            'project-card-${PortfolioContent.projects[index].title}',
          ),
          index: index,
          project: PortfolioContent.projects[index],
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
                const SectionLabel(index: 2, label: 'Builds'),
                const SizedBox(height: 28),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        'Selected builds.',
                        style: Type.display(size: titleSize, tracking: -0.035),
                      ),
                    ),
                    if (width >= 760)
                      Text(
                        '${PortfolioContent.projects.length} WORKS',
                        style: Type.mono(size: 8, color: Palette.faint),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    'Store releases, offline-first tools and open-source experiments. '
                    'Open a case file for the full build notes.',
                    style: Type.body(size: 14, height: 1.65),
                  ),
                ),
                const SizedBox(height: 38),
                if (twoUp)
                  // One IntrinsicHeight around all rows lets every card in the
                  // grid share the tallest card's height, so the paired builds
                  // always look like equal tiles. The flexible rows split that
                  // height evenly; the gap stays a fixed, non-flex child.
                  IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (
                          var start = 0;
                          start < PortfolioContent.projects.length;
                          start += 2
                        ) ...[
                          if (start > 0) SizedBox(height: gap),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: card(start)),
                                SizedBox(width: gap),
                                Expanded(
                                  child:
                                      start + 1 <
                                          PortfolioContent.projects.length
                                      ? card(start + 1)
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      for (
                        var i = 0;
                        i < PortfolioContent.projects.length;
                        i++
                      ) ...[
                        if (i > 0) SizedBox(height: gap),
                        SizedBox(width: columnWidth, child: card(i)),
                      ],
                    ],
                  ),
                const SizedBox(height: 26),
                if (width < 320) ...[
                  Text(
                    'ARCHIVE / ALGORITHMS · PACKAGES · DSA',
                    style: Type.mono(size: 8, color: Palette.faint),
                  ),
                  const SizedBox(height: 12),
                  _TextAction(
                    label: 'All repositories ↗',
                    onTap: () => openExternal(PortfolioContent.profile.github),
                  ),
                ] else
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'ARCHIVE / ALGORITHMS · PACKAGES · DSA',
                          style: Type.mono(size: 8, color: Palette.faint),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _TextAction(
                        label: 'All repositories ↗',
                        onTap: () =>
                            openExternal(PortfolioContent.profile.github),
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

class _ProjectCard extends StatefulWidget {
  const _ProjectCard({super.key, required this.index, required this.project});

  final int index;
  final ProjectEntry project;

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final accent = project.accent;
    final compact = MediaQuery.sizeOf(context).width < 240;
    return MouseRegion(
      cursor: SystemMouseCursors.none,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: _hovered
              ? Color.lerp(Palette.surface, accent, 0.07)
              : Palette.surface.withValues(alpha: 0.94),
          border: Border.all(
            color: _hovered ? accent.withValues(alpha: 0.6) : Palette.line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 2, color: _hovered ? accent : Palette.line),
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 22,
                compact ? 16 : 20,
                compact ? 14 : 22,
                compact ? 16 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        (widget.index + 1).toString().padLeft(2, '0'),
                        style: Type.mono(size: 8.5, color: accent),
                      ),
                      const SizedBox(width: 9),
                      Container(width: 16, height: 1, color: Palette.faint),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          project.status.toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: Type.mono(size: 7.5, color: Palette.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    project.title,
                    style: Type.display(
                      size: compact ? 22 : 27,
                      tracking: -0.03,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    project.tagline,
                    style: Type.body(size: 13, color: accent, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    project.description,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: Type.body(size: 12.5, height: 1.6),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tag in project.tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Palette.line),
                          ),
                          child: Text(tag, style: Type.mono(size: 8)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      GhostButton(
                        key: ValueKey('case-${project.title}'),
                        label: 'Case file',
                        icon: '+',
                        onTap: () => _openProjectDetail(context, project),
                        semanticLabel: 'Open the ${project.title} case file',
                      ),
                      for (final link in project.links)
                        GhostButton(
                          label: link.label,
                          icon: '↗',
                          onTap: () => openExternal(link.url),
                          semanticLabel: '${link.label} — ${project.title}',
                        ),
                    ],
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

class _TextAction extends StatefulWidget {
  const _TextAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_TextAction> createState() => _TextActionState();
}

class _TextActionState extends State<_TextAction> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _focused;
    return Semantics(
      button: true,
      label: widget.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.none,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.none,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active ? Palette.accent : Palette.line,
                  ),
                ),
              ),
              child: Text(
                widget.label.toUpperCase(),
                style: Type.label(
                  size: 8,
                  color: active ? Palette.accent : Palette.ink,
                  tracking: 1.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
