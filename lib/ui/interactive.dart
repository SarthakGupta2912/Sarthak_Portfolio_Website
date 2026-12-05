import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A clickable surface with hover and keyboard-focus states. The builder
/// receives both so every control can draw a visible focus ring.
class Interactive extends StatefulWidget {
  const Interactive({
    super.key,
    required this.builder,
    required this.onTap,
    this.semanticLabel,
    this.semanticHint,
    this.enabled = true,
  });

  final Widget Function(BuildContext context, bool hovered, bool focused) builder;
  final VoidCallback onTap;
  final String? semanticLabel;
  final String? semanticHint;
  final bool enabled;

  @override
  State<Interactive> createState() => _InteractiveState();
}

class _InteractiveState extends State<Interactive> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final child = FocusableActionDetector(
      enabled: widget.enabled,
      mouseCursor: SystemMouseCursors.none,
      onShowHoverHighlight: (value) {
        if (_hovered == value) return;
        setState(() => _hovered = value);
      },
      onShowFocusHighlight: (value) {
        if (_focused == value) return;
        setState(() => _focused = value);
      },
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
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? widget.onTap : null,
          child: widget.builder(context, _hovered, _focused),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      child: child,
    );
  }
}
