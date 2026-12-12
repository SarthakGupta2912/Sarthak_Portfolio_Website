import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../content/content.dart';
import '../../core/palette.dart';
import '../../resume/resume_download.dart';
// Deferred: the PDF generator (and the `pdf` package) only runs when the
// visitor taps Download resume, so it stays out of the first-load bundle.
import '../../resume/resume_pdf.dart' deferred as resume_pdf_lib;
import '../links.dart';
import '../section_frame.dart';

/// Generates the resume from the live site content and hands it to the
/// browser, so every tap produces a current PDF instead of a stale file.
Future<void> _downloadResume(BuildContext context) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await resume_pdf_lib.loadLibrary();
    if (!context.mounted) return;
    final bytes = await resume_pdf_lib.buildResumePdf();
    downloadPdf(bytes, 'Sarthak_Gupta_Resume.pdf');
  } catch (_) {
    messenger?.showSnackBar(
      const SnackBar(
        content: Text('Could not generate the resume PDF'),
        duration: Duration(seconds: 3),
        backgroundColor: Palette.surface,
      ),
    );
  }
}

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gutter = contentGutter(width);
        final wide = width >= 960;
        final titleSize = wide
            ? 68.0
            : (width >= 640 ? 50.0 : (width >= 240 ? 38.0 : 26.0));

        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel(index: 5, label: 'Transmit'),
            const SizedBox(height: 30),
            Text(
              PortfolioContent.contact.title,
              style: Type.display(size: titleSize, tracking: -0.045),
            ),
            const SizedBox(height: 20),
            Text(
              PortfolioContent.contact.body,
              style: Type.body(size: wide ? 16 : 14.5, height: 1.6),
            ),
            const SizedBox(height: 30),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GhostButton(
                  label: 'Send a signal',
                  icon: '↗',
                  filled: true,
                  onTap: () => openEmail(PortfolioContent.profile.email),
                  semanticLabel: 'Email Sarthak Gupta',
                ),
                GhostButton(
                  label: 'Download resume',
                  icon: '↓',
                  onTap: () => _downloadResume(context),
                  semanticLabel: 'Download the resume as a PDF',
                ),
                _CopyEmail(
                  onCopied: () {
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      const SnackBar(
                        content: Text('Email copied'),
                        duration: Duration(seconds: 2),
                        backgroundColor: Palette.surface,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        );

        return ContentScrim(
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, contentTop(width), gutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONTACT / OPEN CHANNEL',
                  style: Type.mono(size: 8, color: Palette.faint),
                ),
                const SizedBox(height: 34),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: copy),
                      const SizedBox(width: 64),
                      Expanded(flex: 4, child: const _Channels()),
                    ],
                  )
                else ...[
                  copy,
                  const SizedBox(height: 44),
                  const _Channels(),
                ],
                const SizedBox(height: 64),
                const _Footer(),
                const SizedBox(height: 96),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Channels extends StatelessWidget {
  const _Channels();

  @override
  Widget build(BuildContext context) {
    final channels = <({String label, String value, String url})>[
      (
        label: 'Email',
        value: PortfolioContent.profile.email,
        url: 'mailto:${PortfolioContent.profile.email}',
      ),
      (
        label: 'LinkedIn',
        value: 'in/sarthakgupta2912',
        url: PortfolioContent.profile.linkedin,
      ),
      (
        label: 'GitHub',
        value: 'SarthakGupta2912',
        url: PortfolioContent.profile.github,
      ),
      (
        label: 'Portfolio',
        value: 'live site',
        url: PortfolioContent.profile.portfolio,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('CHANNELS', style: Type.label(size: 8.5, color: Palette.ink)),
            const Spacer(),
            Text('04', style: Type.mono(size: 8, color: Palette.faint)),
          ],
        ),
        const SizedBox(height: 10),
        Container(height: 1, color: Palette.accent.withValues(alpha: 0.55)),
        for (final channel in channels)
          _ChannelRow(
            label: channel.label,
            value: channel.value,
            url: channel.url,
          ),
        const SizedBox(height: 18),
        Row(
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Palette.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                PortfolioContent.profile.location.toUpperCase(),
                style: Type.label(
                  size: 7.5,
                  color: Palette.muted,
                  tracking: 1.4,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChannelRow extends StatefulWidget {
  const _ChannelRow({
    required this.label,
    required this.value,
    required this.url,
  });

  final String label;
  final String value;
  final String url;

  @override
  State<_ChannelRow> createState() => _ChannelRowState();
}

class _ChannelRowState extends State<_ChannelRow> {
  bool _hovered = false;
  bool _focused = false;

  void _open() {
    final url = widget.url;
    if (url.startsWith('mailto:')) {
      openEmail(url.substring('mailto:'.length));
    } else {
      openExternal(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _focused;
    return Semantics(
      link: true,
      label: '${widget.label}: ${widget.value}',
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
              _open();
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
            onTap: _open,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                border: const Border(bottom: BorderSide(color: Palette.line)),
                color: active
                    ? Palette.accent.withValues(alpha: 0.035)
                    : Colors.transparent,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 66,
                    child: Text(
                      widget.label.toUpperCase(),
                      style: Type.label(
                        size: 7.5,
                        color: active ? Palette.accent : Palette.faint,
                        tracking: 1.3,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.value,
                      style: Type.body(
                        size: 13,
                        color: active ? Palette.ink : Palette.muted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '↗',
                    style: Type.mono(
                      size: 11,
                      color: active ? Palette.accent : Palette.faint,
                      tracking: 0,
                    ),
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

class _CopyEmail extends StatefulWidget {
  const _CopyEmail({required this.onCopied});

  final VoidCallback onCopied;

  @override
  State<_CopyEmail> createState() => _CopyEmailState();
}

class _CopyEmailState extends State<_CopyEmail> {
  bool _hovered = false;
  bool _focused = false;
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(
      ClipboardData(text: PortfolioContent.profile.email),
    );
    if (!mounted) return;
    setState(() => _copied = true);
    widget.onCopied();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _focused;
    return Semantics(
      button: true,
      label: 'Copy email address',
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
              _copy();
              return null;
            },
          ),
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.none,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: _copy,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active ? Palette.accent : Palette.faint,
                  ),
                ),
              ),
              child: Text(
                _copied ? 'COPIED ✓' : 'COPY EMAIL',
                style: Type.label(
                  size: 8,
                  color: active ? Palette.accent : Palette.muted,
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

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        final left = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              PortfolioContent.contact.closing,
              style: Type.body(
                size: 13,
                color: Palette.ink.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${PortfolioContent.contact.footer}  ·  ${DateTime.now().year}',
              style: Type.mono(size: 8, color: Palette.faint),
            ),
          ],
        );
        final right = Text(
          '${PortfolioContent.profile.location.toUpperCase()}  ·  ${PortfolioContent.profile.stack}',
          style: Type.mono(size: 8, color: Palette.faint),
        );
        return Column(
          children: [
            Container(height: 1, color: Palette.line),
            const SizedBox(height: 18),
            if (compact)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [left, const SizedBox(height: 14), right],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: left),
                  const SizedBox(width: 24),
                  right,
                ],
              ),
          ],
        );
      },
    );
  }
}
