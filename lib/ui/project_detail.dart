import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../content/content.dart';
import '../core/palette.dart';
import 'links.dart';
import 'section_frame.dart';

Future<void> showProjectDetail(BuildContext context, ProjectEntry project) {
  return showDialog<void>(
    context: context,
    barrierColor: Palette.background.withValues(alpha: 0.82),
    barrierDismissible: true,
    builder: (dialogContext) => ProjectDetailDialog(project: project),
  );
}

class ProjectDetailDialog extends StatelessWidget {
  const ProjectDetailDialog({super.key, required this.project});

  final ProjectEntry project;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          Navigator.of(context).maybePop();
        },
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          backgroundColor: Palette.surface,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: Palette.line),
            borderRadius: BorderRadius.zero,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720, maxHeight: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 26, 28, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.only(top: 4),
                        color: project.accent,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          project.status.toUpperCase(),
                          style: Type.label(
                            size: 8.5,
                            color: Palette.muted,
                            tracking: 1.8,
                          ),
                        ),
                      ),
                      _CloseButton(
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(project.title, style: Type.display(size: 42)),
                  const SizedBox(height: 8),
                  Text(
                    project.tagline,
                    style: Type.body(size: 16, color: Palette.ink),
                  ),
                  const SizedBox(height: 22),
                  Container(height: 1, color: Palette.line),
                  const SizedBox(height: 22),
                  Text(
                    project.description,
                    style: Type.body(size: 14.5, height: 1.7),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'INSIDE THE BUILD',
                    style: Type.label(size: 8.5, color: project.accent),
                  ),
                  const SizedBox(height: 12),
                  for (final highlight in project.highlights)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Container(
                              width: 12,
                              height: 1,
                              color: Palette.faint,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              highlight,
                              style: Type.body(size: 13.5, height: 1.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final tag in project.tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Palette.line),
                          ),
                          child: Text(tag, style: Type.mono(size: 9)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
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
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatefulWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_CloseButton> createState() => _CloseButtonState();
}

class _CloseButtonState extends State<_CloseButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _focused;
    return FocusableActionDetector(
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
          child: Semantics(
            button: true,
            label: 'Close project details',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                border: Border.all(
                  color: active ? Palette.accent : Palette.line,
                ),
              ),
              child: Text(
                'CLOSE ✕',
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
