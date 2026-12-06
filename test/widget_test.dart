import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sarthak_portfolio/app.dart';
import 'package:sarthak_portfolio/ui/sections/about_section.dart';
import 'package:sarthak_portfolio/ui/sections/projects_section.dart';

void _useSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpSite(
  WidgetTester tester, {
  Size size = const Size(1440, 900),
}) async {
  _useSize(tester, size);
  await tester.pumpWidget(const PortfolioApp(sceneEnabled: false));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1500));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _openStation(WidgetTester tester, String id) async {
  await tester.tap(find.byKey(ValueKey('nav-$id')));
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('renders the hero signal and the station navigation', (
    WidgetTester tester,
  ) async {
    await _pumpSite(tester);

    expect(
      find.textContaining('offline-first', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Sarthak Gupta | Signal in the Dark'), findsNothing);
    for (final id in const [
      'hero',
      'about',
      'projects',
      'skills',
      'chess',
      'contact',
    ]) {
      expect(find.byKey(ValueKey('nav-$id')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hero button travels to the profile station', (
    WidgetTester tester,
  ) async {
    await _pumpSite(tester);

    await tester.tap(find.byKey(const Key('hero-explore')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.byType(AboutSection), findsOneWidget);
    expect(find.text('Offline-first by default.'), findsOneWidget);
    expect(find.textContaining('BigVision Software Services'), findsOneWidget);
  });

  testWidgets('navigation reveals the builds and opens a case file', (
    WidgetTester tester,
  ) async {
    await _pumpSite(tester);
    await _openStation(tester, 'projects');

    expect(find.byType(ProjectsSection), findsOneWidget);
    expect(find.text('Fridge Roulette'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('project-card-Fridge Roulette')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('case-Fridge Roulette')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('INSIDE THE BUILD'), findsOneWidget);
    expect(
      find.textContaining('Qwen2.5 0.5B streamed token-by-token'),
      findsOneWidget,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('INSIDE THE BUILD'), findsNothing);
  });

  testWidgets('arrow keys move one station at a time', (
    WidgetTester tester,
  ) async {
    await _pumpSite(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Offline-first by default.'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(
      find.textContaining('offline-first', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('the offline switch pauses the scene and shows a badge', (
    WidgetTester tester,
  ) async {
    await _pumpSite(tester);

    await tester.tap(find.text('OFFLINE'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('OFFLINE MODE  ·  3D PAUSED'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the dev overlay toggles with the tilde key', (
    WidgetTester tester,
  ) async {
    await _pumpSite(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.backquote);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('DEV / SIGNAL'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.backquote);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('DEV / SIGNAL'), findsNothing);
  });

  testWidgets('build cards share one height and width on desktop', (
    WidgetTester tester,
  ) async {
    await _pumpSite(tester);
    await _openStation(tester, 'projects');

    const titles = ['Fridge Roulette', 'LIMS', 'PathKosh', 'More on GitHub'];
    final sizes = [
      for (final title in titles)
        tester.getSize(find.byKey(ValueKey('project-card-$title'))),
    ];

    expect(
      sizes.every((size) => (size.width - sizes.first.width).abs() < 0.5),
      isTrue,
    );
    expect(
      sizes.every((size) => (size.height - sizes.first.height).abs() < 0.5),
      isTrue,
    );
  });

  for (final size in const [
    Size(160, 800),
    Size(160, 160),
    Size(200, 800),
    Size(240, 800),
    Size(256, 144),
    Size(320, 240),
    Size(320, 800),
    Size(360, 800),
    Size(768, 1024),
    Size(1440, 900),
  ]) {
    testWidgets(
      'lays out every station at ${size.width.toInt()}x${size.height.toInt()}',
      (WidgetTester tester) async {
        await _pumpSite(tester, size: size);

        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        scrollable.position.jumpTo(scrollable.position.maxScrollExtent * 0.5);
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Fridge Roulette'), findsOneWidget);
        expect(find.text('PathKosh'), findsOneWidget);

        scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text("Let's make something useful."), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
