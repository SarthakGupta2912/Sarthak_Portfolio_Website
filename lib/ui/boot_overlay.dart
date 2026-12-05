import 'package:flutter/material.dart';

import '../core/palette.dart';

class BootOverlay extends StatelessWidget {
  const BootOverlay({super.key, required this.complete});

  final bool complete;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: complete,
      child: AnimatedOpacity(
        opacity: complete ? 0 : 1,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOut,
        child: ColoredBox(
          color: Palette.background,
          child: Stack(
            children: [
              Positioned(
                left: 28,
                top: 24,
                child: Text('SG.', style: Type.display(size: 22, tracking: -0.02)),
              ),
              Positioned(
                right: 28,
                top: 28,
                child: Text(
                  'PORTFOLIO / SIGNAL IN THE DARK',
                  style: Type.label(size: 8.5, color: Palette.faint),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'ACQUIRING SIGNAL',
                      style: Type.label(
                        size: 9,
                        color: Palette.accent,
                        tracking: 3.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'SARTHAK GUPTA',
                        style: Type.display(size: 58, tracking: -0.045),
                      ),
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: 220,
                      height: 2,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 1050),
                        curve: Curves.easeInOutCubic,
                        builder: (context, value, _) => Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: value,
                            child: const ColoredBox(color: Palette.accent),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'FLUTTER  ·  WEBGL  ·  ON-DEVICE',
                      style: Type.mono(size: 8.5, color: Palette.faint),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 28,
                bottom: 24,
                child: Text(
                  'LOADING LOCAL ASSETS — NO NETWORK',
                  style: Type.mono(size: 8, color: Palette.faint),
                ),
              ),
              Positioned(
                right: 28,
                bottom: 24,
                child: Text(
                  '00 — 05',
                  style: Type.mono(size: 9, color: Palette.accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
