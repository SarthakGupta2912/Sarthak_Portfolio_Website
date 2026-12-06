import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/palette.dart';

double contentGutter(double width) {
  if (width >= 1400) return 72;
  if (width >= 1000) return 52;
  if (width >= 640) return 32;
  if (width >= 480) return 24;
  if (width >= 320) return 16;
  if (width >= 240) return 12;
  return 8;
}

double contentTop(double width) {
  if (width >= 720) return Metrics.navHeight + 58;
  if (width >= 480) return Metrics.navHeight + 40;
  if (width >= 320) return Metrics.navHeight + 28;
  return Metrics.navHeight + 18;
}

/// Small "01 — SIGNAL" marker used at the top of every station.
class SectionLabel extends StatelessWidget {
  const SectionLabel({
    super.key,
    required this.index,
    required this.label,
    this.color = Palette.accent,
  });

  final int index;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          index.toString().padLeft(2, '0'),
          style: Type.mono(size: 9, color: color, tracking: 1.8),
        ),
        const SizedBox(width: 10),
        Container(width: 22, height: 1, color: Palette.line),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            label.toUpperCase(),
            style: Type.label(size: 8.5, color: Palette.muted),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// A soft dark wash behind station copy so the 3D world can breathe on the
/// opposite side without hurting legibility.
class ContentScrim extends StatelessWidget {
  const ContentScrim({
    super.key,
    required this.child,
    this.alignment = Alignment.centerLeft,
    this.dense = false,
  });

  final Widget child;
  final Alignment alignment;

  /// Adds a flat veil under the gradient. Used by the hero on narrow screens,
  /// where the headline spans the full width and the 3D scene sits directly
  /// behind it.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final strong = alignment == Alignment.centerLeft;
    final width = MediaQuery.sizeOf(context).width;
    // At 500% browser zoom the viewport is ~240-280 CSS px. The scene then
    // sits directly under every line of copy, so dim it across the whole
    // station instead of only on the scene side.
    final veil = width < 300 ? 0.88 : 0.55;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dense || width < 300
            ? Palette.background.withValues(alpha: veil)
            : Colors.transparent,
        gradient: LinearGradient(
          begin: strong ? Alignment.centerLeft : Alignment.bottomCenter,
          end: strong ? Alignment.centerRight : Alignment.topCenter,
          colors: strong
              ? [
                  Palette.background.withValues(alpha: 0.95),
                  Palette.background.withValues(alpha: 0.72),
                  Palette.background.withValues(alpha: 0.0),
                ]
              : [
                  Palette.background.withValues(alpha: 0.92),
                  Palette.background.withValues(alpha: 0.25),
                  Palette.background.withValues(alpha: 0.0),
                ],
          stops: const [0.0, 0.62, 1.0],
        ),
      ),
      child: child,
    );
  }
}

/// A bordered editorial row used by the experience timeline and contact list.
class HairlineRow extends StatelessWidget {
  const HairlineRow({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 18),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Palette.line)),
      ),
      child: child,
    );
  }
}

/// Outlined call-to-action built from the raw Interactive surface so it keeps
/// the custom cursor and the accent focus ring.
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.semanticLabel,
    this.icon,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;
  final String? semanticLabel;
  final String? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return _GhostButtonBody(
      label: label,
      onTap: onTap,
      semanticLabel: semanticLabel,
      icon: icon,
      filled: filled,
    );
  }
}

class _GhostButtonBody extends StatefulWidget {
  const _GhostButtonBody({
    required this.label,
    required this.onTap,
    this.semanticLabel,
    this.icon,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;
  final String? semanticLabel;
  final String? icon;
  final bool filled;

  @override
  State<_GhostButtonBody> createState() => _GhostButtonBodyState();
}

class _GhostButtonBodyState extends State<_GhostButtonBody> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _focused;
    final compact = MediaQuery.sizeOf(context).width < 380;
    final background = widget.filled
        ? (active ? Palette.accent : Palette.ink)
        : (active ? Palette.accent.withValues(alpha: 0.1) : Colors.transparent);
    final foreground = widget.filled
        ? Palette.background
        : (active ? Palette.accent : Palette.ink);
    return Semantics(
      button: true,
      label: widget.semanticLabel ?? widget.label,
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
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 16,
                vertical: compact ? 10 : 13,
              ),
              decoration: BoxDecoration(
                color: background,
                border: Border.all(
                  color: active ? Palette.accent : Palette.line,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      widget.label.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Type.label(
                        size: compact ? 7.5 : 8.5,
                        color: foreground,
                        tracking: compact ? 1.3 : 1.7,
                      ),
                    ),
                  ),
                  if (widget.icon != null) ...[
                    SizedBox(width: compact ? 6 : 10),
                    Text(
                      widget.icon!,
                      style: Type.mono(
                        size: compact ? 9 : 10,
                        color: foreground,
                        tracking: 0,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
