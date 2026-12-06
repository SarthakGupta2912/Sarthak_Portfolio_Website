import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'core/palette.dart';
import 'core/portfolio_controller.dart';
import 'core/quality.dart';
import 'scene/portfolio_scene.dart';
import 'ui/boot_overlay.dart';
import 'ui/chrome.dart';
import 'ui/cursor_layer.dart';
import 'ui/poster_backdrop.dart';
import 'ui/section_frame.dart';
import 'ui/sections/about_section.dart';
import 'ui/sections/chess_section.dart';
import 'ui/sections/contact_section.dart';
import 'ui/sections/hero_section.dart';
import 'ui/sections/projects_section.dart';
import 'ui/sections/skills_section.dart';

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key, this.sceneEnabled = true});

  /// Turned off in widget tests and when `?fallback=1` is present.
  final bool sceneEnabled;

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  final ValueNotifier<Offset> _cursor = ValueNotifier(Offset.zero);
  final ValueNotifier<bool> _cursorVisible = ValueNotifier(false);

  @override
  void dispose() {
    _cursor.dispose();
    _cursorVisible.dispose();
    super.dispose();
  }

  void _trackPointer(PointerEvent event) {
    final mouseLike =
        event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.stylus ||
        event.kind == PointerDeviceKind.invertedStylus;
    if (!mouseLike) {
      if (_cursorVisible.value) _cursorVisible.value = false;
      return;
    }
    _cursor.value = event.localPosition;
    if (!_cursorVisible.value) _cursorVisible.value = true;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sarthak Gupta | Flutter & On-Device AI Engineer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Palette.background,
        canvasColor: Palette.background,
        fontFamily: 'Inter',
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        colorScheme: const ColorScheme.dark(
          primary: Palette.accent,
          secondary: Palette.accent,
          surface: Palette.surface,
          onSurface: Palette.ink,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Palette.accent,
          selectionColor: Color(0x33C8FF3D),
          selectionHandleColor: Palette.accent,
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Palette.surface,
          contentTextStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: Palette.ink,
          ),
        ),
      ),
      scrollBehavior: const _SiteScrollBehavior(),
      builder: (context, child) {
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerHover: _trackPointer,
          onPointerMove: _trackPointer,
          onPointerDown: _trackPointer,
          child: ValueListenableBuilder<bool>(
            valueListenable: _cursorVisible,
            builder: (context, visible, inner) {
              return MouseRegion(
                cursor: visible
                    ? SystemMouseCursors.none
                    : SystemMouseCursors.basic,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    inner ?? const SizedBox.shrink(),
                    CursorLayer(position: _cursor, visible: visible),
                  ],
                ),
              );
            },
            child: child,
          ),
        );
      },
      home: PortfolioSite(sceneEnabled: widget.sceneEnabled),
    );
  }
}

class _SiteScrollBehavior extends MaterialScrollBehavior {
  const _SiteScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.invertedStylus,
  };
}

class PortfolioSite extends StatefulWidget {
  const PortfolioSite({super.key, required this.sceneEnabled});

  final bool sceneEnabled;

  @override
  State<PortfolioSite> createState() => _PortfolioSiteState();
}

class _PortfolioSiteState extends State<PortfolioSite>
    with SingleTickerProviderStateMixin {
  late final PortfolioController _controller;
  late final Widget _sceneWidget;
  final ScrollController _scroll = ScrollController();
  final List<GlobalKey> _sectionKeys = List<GlobalKey>.generate(
    PortfolioController.stationCount,
    (_) => GlobalKey(),
  );
  final ValueNotifier<double> _docProgress = ValueNotifier(0);
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  Timer? _bootMin;
  Timer? _bootMax;
  bool _minBootElapsed = false;
  List<double>? _anchors;
  Size? _measuredSize;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    final hints = probeDevice();
    final forced = forcedTierFromUrl();
    final reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    _reduceMotion = reduceMotion;
    final forceFallback = Uri.base.queryParameters['fallback'] == '1';
    final sceneSupported =
        widget.sceneEnabled && !forceFallback && hints.webgl2;
    _controller = PortfolioController(
      tier: chooseTier(hints, forced: forced),
      reduceMotion: reduceMotion,
      webglSupported: sceneSupported,
    );
    _sceneWidget = PortfolioScene(controller: _controller);
    _controller.addListener(_onControllerChanged);
    _scroll.addListener(_handleScroll);
    _ticker = createTicker(_onTick);
    HardwareKeyboard.instance.addHandler(_onKeyEvent);

    _bootMin = Timer(const Duration(milliseconds: 900), () {
      _minBootElapsed = true;
      _maybeFinishBoot();
    });
    _bootMax = Timer(const Duration(milliseconds: 1450), () {
      _controller.completeBoot();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureAnchors();
      _scheduleWatchdog();
    });
  }

  void _scheduleWatchdog() {
    if (_controller.sceneFailed || _controller.offline) return;
    Future<void>.delayed(const Duration(seconds: 9), () {
      if (!mounted) return;
      if (!_controller.sceneReady) _controller.markSceneFailed();
    });
  }

  void _onControllerChanged() {
    _maybeFinishBoot();
  }

  void _maybeFinishBoot() {
    if (_controller.sceneReady &&
        _minBootElapsed &&
        !_controller.bootComplete) {
      _controller.completeBoot();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1000000;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.25) return;
    _controller.tick(dt);
    if ((_controller.target - _controller.progress).abs() < 0.00002) {
      _ticker.stop();
      _lastTick = Duration.zero;
    }
  }

  void _ensureTicking() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _measureAnchors() {
    if (!mounted) return;
    final anchors = <double>[];
    for (final key in _sectionKeys) {
      final context = key.currentContext;
      final object = context?.findRenderObject();
      if (object == null) return;
      final viewport = RenderAbstractViewport.of(object);
      anchors.add(viewport.getOffsetToReveal(object, 0.0).offset);
    }
    _anchors = anchors;
    _handleScroll();
  }

  void _handleScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final max = position.maxScrollExtent;
    final pixels = position.pixels;
    _docProgress.value = max <= 0 ? 0 : (pixels / max).clamp(0.0, 1.0);
    _controller.setTargetProgress(_progressForPixels(pixels));
    _ensureTicking();
  }

  double _progressForPixels(double pixels) {
    final anchors = _anchors;
    if (anchors == null || anchors.length < PortfolioController.stationCount) {
      if (!_scroll.hasClients) return 0;
      final max = _scroll.position.maxScrollExtent;
      return max <= 0 ? 0 : (pixels / max).clamp(0.0, 1.0);
    }
    for (var i = 0; i < PortfolioController.stationGaps; i++) {
      final start = anchors[i];
      final end = anchors[i + 1];
      if (pixels <= end) {
        final span = end - start;
        final t = span <= 0
            ? (pixels >= end ? 1.0 : 0.0)
            : ((pixels - start) / span).clamp(0.0, 1.0);
        return (i + t) / PortfolioController.stationGaps;
      }
    }
    return 1;
  }

  void _goTo(int station) {
    final index = station.clamp(0, PortfolioController.stationCount - 1);
    _measureAnchors();
    final anchors = _anchors;
    final max = _scroll.hasClients ? _scroll.position.maxScrollExtent : 0.0;
    final double target;
    if (anchors != null && anchors.length > index) {
      target = anchors[index].clamp(0.0, max);
    } else {
      target = max * index / PortfolioController.stationGaps;
    }
    _scroll.animateTo(
      target,
      duration: Duration(milliseconds: _reduceMotion ? 80 : 900),
      curve: Curves.easeInOutCubic,
    );
  }

  bool _onKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isAltPressed) {
      return false;
    }
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backquote ||
        key == LogicalKeyboardKey.tilde) {
      if (!_controller.devToolsAvailable) return false;
      _controller.toggleDevOverlay();
      return true;
    }
    int? target;
    final current =
        (_progressForPixels(_scroll.hasClients ? _scroll.position.pixels : 0) *
                PortfolioController.stationGaps)
            .round();

    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.space) {
      target = current + 1;
    } else if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.pageUp) {
      target = current - 1;
    } else if (key == LogicalKeyboardKey.home) {
      target = 0;
    } else if (key == LogicalKeyboardKey.end) {
      target = PortfolioController.stationCount - 1;
    } else {
      const digits = [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit5,
        LogicalKeyboardKey.digit6,
      ];
      final index = digits.indexOf(key);
      if (index >= 0) target = index;
    }

    if (target == null) return false;
    _goTo(target);
    return true;
  }

  @override
  void dispose() {
    _bootMin?.cancel();
    _bootMax?.cancel();
    _ticker.dispose();
    HardwareKeyboard.instance.removeHandler(_onKeyEvent);
    _controller.removeListener(_onControllerChanged);
    _scroll.removeListener(_handleScroll);
    _scroll.dispose();
    _docProgress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (_measuredSize != size) {
      _measuredSize = size;
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureAnchors());
    }

    final sections = <Widget>[
      HeroSection(onExplore: () => _goTo(1)),
      const AboutSection(),
      const ProjectsSection(),
      const SkillsSection(),
      const ChessSection(),
      const ContactSection(),
    ];

    return Scaffold(
      backgroundColor: Palette.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  final failed = _controller.sceneFailed;
                  // While the live canvas is behind the copy, the poster is
                  // fully occluded. Dropping it saves a full-window layer on
                  // every scroll frame and it returns instantly on fallback.
                  if (_controller.sceneReady &&
                      !failed &&
                      !_controller.offline) {
                    return const SizedBox.shrink();
                  }
                  return PosterBackdrop(active: _controller.offline || failed);
                },
              ),
            ),
          ),
          if (widget.sceneEnabled)
            Positioned.fill(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  if (_controller.sceneFailed) {
                    return const SizedBox.shrink();
                  }
                  return Offstage(
                    offstage: _controller.offline,
                    child: _sceneWidget,
                  );
                },
              ),
            ),
          Positioned.fill(
            child: CustomScrollView(
              controller: _scroll,
              physics: const ClampingScrollPhysics(),
              slivers: [
                for (var i = 0; i < sections.length; i++)
                  SliverToBoxAdapter(
                    child: KeyedSubtree(
                      key: _sectionKeys[i],
                      child: RepaintBoundary(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: size.height),
                          child: sections[i],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 2,
            child: RepaintBoundary(
              child: ValueListenableBuilder<double>(
                valueListenable: _docProgress,
                builder: (context, value, _) => ColoredBox(
                  color: Palette.line.withValues(alpha: 0.55),
                  child: ProgressRail(progress: value),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: RepaintBoundary(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => TopBar(
                  controller: _controller,
                  station: _controller.station,
                  onSelect: _goTo,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 100,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: _controller.station == 0 ? 0 : 1,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00050505), Color(0xEB050505)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: contentGutter(size.width),
            right: contentGutter(size.width),
            bottom: 14,
            child: RepaintBoundary(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  final visible = _controller.station != 0;
                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: visible ? 1 : 0,
                    child: IgnorePointer(
                      ignoring: !visible,
                      child: BottomStatus(
                        station: _controller.station,
                        wide: size.width >= 760,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (size.width >= 360)
            Positioned(
              right: contentGutter(size.width),
              bottom: 56,
              child: RepaintBoundary(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final visible = _controller.station != 0;
                    return AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: visible ? 1 : 0,
                      child: IgnorePointer(
                        ignoring: !visible,
                        child: StationDots(
                          station: _controller.station,
                          onSelect: _goTo,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          Positioned(
            top: Metrics.navHeight + 12,
            right: contentGutter(size.width),
            child: RepaintBoundary(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => ModeBadge(controller: _controller),
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 58,
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _controller.devOverlay
                  ? DevOverlay(controller: _controller)
                  : const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) =>
                  BootOverlay(complete: _controller.bootComplete),
            ),
          ),
        ],
      ),
    );
  }
}
