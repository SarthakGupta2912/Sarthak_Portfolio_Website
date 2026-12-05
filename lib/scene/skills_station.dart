import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../core/palette.dart';
import 'scene_kit.dart';
import 'station.dart';

class SkillsStation implements SceneStation {
  SkillsStation() {
    group = SceneKit.group()..position.setValues(0, 0.4, -88);

    for (var i = 0; i < 4; i++) {
      final radius = 3.9 + i * 1.2;
      final color = i.isEven ? Palette.sceneAccent : Palette.sceneInk;
      final tilt = three.Group()
        ..rotation.x = 0.35 + i * 0.3
        ..rotation.y = i * 0.42
        ..rotation.z = i * 0.18;

      final torus = SceneKit.mesh(
        three.TorusGeometry(radius, 0.016, 6, 180),
        color: color,
        opacity: i.isEven ? 0.62 : 0.26,
        additive: i.isEven,
      );
      tilt.add(torus);

      final orbit = three.Group();
      final markers = <three.Vector3>[];
      final markerCount = 3 + i;
      for (var k = 0; k < markerCount; k++) {
        final angle = k / markerCount * math.pi * 2;
        markers.add(three.Vector3(
          math.cos(angle) * radius,
          math.sin(angle) * radius,
          0,
        ));
      }
      orbit.add(SceneKit.points(
        markers,
        color: color,
        size: 0.14,
        opacity: 0.95,
      ));
      tilt.add(orbit);

      group.add(tilt);
      _orbits.add(orbit);
      _speeds.add(0.08 + i * 0.035);
      _tilts.add(tilt);
    }

    group.add(SceneKit.mesh(
      three.SphereGeometry(0.55, 16, 12),
      color: Palette.sceneAccent,
      wireframe: true,
      opacity: 0.4,
      additive: true,
    ));

    final random = math.Random(31);
    final shell = <three.Vector3>[];
    for (var i = 0; i < 340; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final b = (random.nextDouble() - 0.5) * math.pi;
      final r = 2.2 + random.nextDouble() * 7.6;
      shell.add(three.Vector3(
        math.cos(a) * math.cos(b) * r,
        math.sin(b) * r,
        math.sin(a) * math.cos(b) * r,
      ));
    }
    _shell = SceneKit.points(
      shell,
      color: Palette.sceneInk,
      size: 0.042,
      opacity: 0.3,
    );
    group.add(_shell);
  }

  @override
  late final three.Object3D group;
  late final three.Points _shell;
  final List<three.Group> _orbits = [];
  final List<three.Group> _tilts = [];
  final List<double> _speeds = [];

  @override
  void update(double time, double local) {
    group.rotation.y = math.sin(time * 0.1) * 0.14;
    for (var i = 0; i < _orbits.length; i++) {
      _orbits[i].rotation.z = time * _speeds[i];
      _tilts[i].rotation.y += 0.0006;
    }
  }
}
