import 'dart:async';

import 'package:flutter/material.dart';

import '../content/content.dart';
import '../core/lite_mode.dart';
import '../core/palette.dart';
import '../core/portfolio_controller.dart';
import '../core/quality.dart';
import 'interactive.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.controller,
    required this.station,
    required this.onSelect,
  });

  final PortfolioController controller;
  final int station;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1000;
        final medium = constraints.maxWidth >= 720;
        final tight = constraints.maxWidth < 340;
        return Container(
          height: Metrics.navHeight,
          padding: EdgeInsets.symmetric(horizontal: wide ? 34 : 20),
          decoration: BoxDecoration(
            color: Palette.background.withValues(alpha: 0.94),
            border: Border(
              bottom: BorderSide(color: Palette.line.withValues(alpha: 0.7)),
            ),
          ),
          child: Row(
            children: [
              Interactive(
                onTap: () => onSelect(0),
                semanticLabel: 'Sarthak Gupta, back to the beginning',
                builder: (context, hovered, focused) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: focused || hovered
                            ? Palette.accent
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SG',
                        style: Type.display(size: 19, tracking: -0.03),
                      ),
                      const SizedBox(width: 1),
                      Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.only(top: 9),
                        color: Palette.accent,
                      ),
                    ],
                  ),
                ),
              ),
              if (medium) ...[
                const SizedBox(width: 16),
                Container(width: 1, height: 16, color: Palette.line),
                const SizedBox(width: 16),
                Text(
                  'SOFTWARE ENGINEER',
                  style: Type.label(size: 8, color: Palette.faint),
                ),
              ],
              const Spacer(),
              if (wide)
                ...PortfolioContent.stations.map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _NavItem(
                      item: item,
                      active: station == item.index,
                      onTap: () => onSelect(item.index),
                    ),
                  ),
                )
              else if (!tight)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    '${(station + 1).toString().padLeft(2, '0')} / 06',
                    style: Type.mono(
                      size: 9,
                      color: Palette.ink,
                      tracking: 1.2,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              if (constraints.maxWidth >= 1180) ...[
                const LitePill(),
                const SizedBox(width: 8),
              ],
              OfflinePill(controller: controller, compact: tight),
            ],
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final StationMeta item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Interactive(
      key: ValueKey('nav-${item.id}'),
      onTap: onTap,
      semanticLabel: 'Station ${item.index}: ${item.label}',
      builder: (context, hovered, focused) {
        final lit = active || hovered || focused;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.index.toString().padLeft(2, '0'),
                style: Type.mono(
                  size: 8,
                  color: active ? Palette.accent : Palette.faint,
                  tracking: 1.4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item.label.toUpperCase(),
                style: Type.label(
                  size: 8.5,
                  color: lit ? Palette.ink : Palette.muted,
                  tracking: 1.5,
                ),
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 1,
                width: active ? 24 : (hovered || focused ? 14 : 0),
                color: focused ? Palette.accent : Palette.ink,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One-click escape to the static edition in `web/index.html`. The automatic
/// guard handles sustained low frame rates, but this lets a visitor switch
/// immediately on a browser that feels sluggish.
class LitePill extends StatelessWidget {
  const LitePill({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Switch to the static lightweight edition',
      waitDuration: const Duration(milliseconds: 350),
      child: Interactive(
        onTap: () => enterLiteMode('manual'),
        semanticLabel: 'Lightweight edition',
        builder: (context, hovered, focused) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            border: Border.all(
              color: focused || hovered ? Palette.accent : Palette.line,
            ),
          ),
          child: Text(
            'LITE',
            style: Type.label(
              size: 8,
              color: focused || hovered ? Palette.accent : Palette.muted,
              tracking: 1.6,
            ),
          ),
        ),
      ),
    );
  }
}

class OfflinePill extends StatelessWidget {
  const OfflinePill({
    super.key,
    required this.controller,
    this.compact = false,
  });

  final PortfolioController controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final on = controller.offline;
    return Tooltip(
      message: on
          ? 'Resume the 3D scene'
          : 'Pause the 3D scene and render a lightweight 2D poster',
      waitDuration: const Duration(milliseconds: 350),
      child: Interactive(
        onTap: controller.toggleOffline,
        semanticLabel: 'Offline mode',
        semanticHint: on ? 'Currently on' : 'Currently off',
        builder: (context, hovered, focused) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 9 : 10,
            vertical: compact ? 9 : 7,
          ),
          decoration: BoxDecoration(
            color: on
                ? Palette.accent.withValues(alpha: 0.08)
                : Colors.transparent,
            border: Border.all(
              color: focused || hovered
                  ? Palette.accent
                  : (on ? Palette.accent : Palette.line),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: on ? Palette.accent : Palette.faint,
                  shape: BoxShape.circle,
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: 7),
                Text(
                  'OFFLINE',
                  style: Type.label(
                    size: 8,
                    color: on ? Palette.accent : Palette.muted,
                    tracking: 1.6,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class StationRail extends StatelessWidget {
  const StationRail({super.key, required this.station, required this.onSelect});

  final int station;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final item in PortfolioContent.stations)
          Interactive(
            onTap: () => onSelect(item.index),
            semanticLabel: 'Go to ${item.label}',
            builder: (context, hovered, focused) {
              final active = item.index == station;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: active || hovered || focused ? 1 : 0,
                      child: Text(
                        item.label.toUpperCase(),
                        style: Type.label(
                          size: 8,
                          color: active ? Palette.accent : Palette.muted,
                          tracking: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      item.index.toString().padLeft(2, '0'),
                      style: Type.mono(
                        size: 8,
                        color: active ? Palette.accent : Palette.faint,
                        tracking: 1.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: active ? 26 : (hovered || focused ? 18 : 12),
                      height: 1,
                      color: active ? Palette.accent : Palette.line,
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

class StationDots extends StatelessWidget {
  const StationDots({super.key, required this.station, required this.onSelect});

  final int station;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in PortfolioContent.stations)
          Interactive(
            onTap: () => onSelect(item.index),
            semanticLabel: 'Go to ${item.label}',
            builder: (context, hovered, focused) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: item.index == station ? 22 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: item.index == station
                      ? Palette.accent
                      : (hovered || focused ? Palette.ink : Palette.faint),
                  borderRadius: BorderRadius.circular(1),
                  border: focused ? Border.all(color: Palette.accent) : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class ProgressRail extends StatelessWidget {
  const ProgressRail({super.key, required this.progress, this.vertical = true});

  final double progress;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    if (vertical) {
      return Column(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                heightFactor: value,
                widthFactor: 1,
                child: const ColoredBox(color: Palette.accent),
              ),
            ),
          ),
        ],
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value,
        heightFactor: 1,
        child: const ColoredBox(color: Palette.accent),
      ),
    );
  }
}

class BottomStatus extends StatelessWidget {
  const BottomStatus({super.key, required this.station, required this.wide});

  final int station;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final meta = PortfolioContent.stations[station];
    final end = station == PortfolioContent.stations.length - 1;
    final tight = MediaQuery.sizeOf(context).width < 340;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          meta.index.toString().padLeft(2, '0'),
          style: Type.display(size: 26, color: Palette.accent, tracking: -0.02),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  meta.label.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: Type.label(
                    size: 8.5,
                    color: Palette.ink,
                    tracking: 1.6,
                  ),
                ),
                const SizedBox(height: 3),
                Container(width: 26, height: 1, color: Palette.line),
              ],
            ),
          ),
        ),
        if (!tight) ...[
          const Spacer(),
          if (wide)
            Row(
              children: [
                Text(
                  end ? 'END OF TRANSMISSION' : 'SCROLL TO TRAVEL',
                  style: Type.label(
                    size: 8,
                    color: Palette.faint,
                    tracking: 1.8,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 34,
                  height: 1,
                  color: Palette.accent.withValues(alpha: 0.6),
                ),
              ],
            )
          else
            Text(
              end ? 'END' : 'SCROLL / DRAG',
              style: Type.label(size: 8, color: Palette.faint, tracking: 1.6),
            ),
        ],
      ],
    );
  }
}

class ModeBadge extends StatelessWidget {
  const ModeBadge({super.key, required this.controller});

  final PortfolioController controller;

  @override
  Widget build(BuildContext context) {
    final offline = controller.offline;
    final failed = controller.sceneFailed;
    if (!offline && !failed) return const SizedBox.shrink();
    final text = offline
        ? 'OFFLINE MODE  ·  3D PAUSED'
        : '2D MODE  ·  WEBGL UNAVAILABLE';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Palette.background.withValues(alpha: 0.8),
        border: Border.all(color: Palette.accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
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
          Text(
            text,
            style: Type.label(size: 8, color: Palette.accent, tracking: 1.4),
          ),
        ],
      ),
    );
  }
}

class DevOverlay extends StatefulWidget {
  const DevOverlay({super.key, required this.controller});

  final PortfolioController controller;

  @override
  State<DevOverlay> createState() => _DevOverlayState();
}

class _DevOverlayState extends State<DevOverlay> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 300), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final profile = controller.profile;
    final lines = [
      'FPS       ${controller.fps.toStringAsFixed(1)}',
      'TIER      ${profile.tier.label}',
      'PARTICLES ${profile.particles}',
      'STATION   ${(controller.station + 1).toString().padLeft(2, '0')} / 06',
      'SCALE     ${controller.renderScale.toStringAsFixed(2)}',
      'CAP       ${(profile.maxScenePixels / 1000000).toStringAsFixed(1)} MP',
      if (controller.autoDowngraded) 'AUTO      DOWNGRADED',
      'SCENE     ${controller.sceneFailed ? '2D' : (controller.offline ? 'PAUSED' : 'LIVE')}',
    ];
    return IgnorePointer(
      child: Container(
        width: 178,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Palette.background.withValues(alpha: 0.82),
          border: Border.all(color: Palette.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(width: 4, height: 4, color: Palette.accent),
                const SizedBox(width: 6),
                Text(
                  'DEV / SIGNAL',
                  style: Type.label(size: 7.5, color: Palette.accent),
                ),
              ],
            ),
            const SizedBox(height: 9),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  line,
                  style: Type.mono(size: 8.5, color: Palette.muted),
                ),
              ),
            const SizedBox(height: 4),
            Text(
              '~  TO HIDE',
              style: Type.mono(size: 7.5, color: Palette.faint),
            ),
          ],
        ),
      ),
    );
  }
}
