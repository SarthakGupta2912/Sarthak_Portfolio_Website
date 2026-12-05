import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../core/palette.dart';
import 'scene_kit.dart';
import 'station.dart';

class ContactStation implements SceneStation {
  ContactStation() {
    group = SceneKit.group()..position.setValues(0, 0.6, -142);

    _core = SceneKit.mesh(
      three.SphereGeometry(0.34, 24, 18),
      color: Palette.sceneAccent,
      additive: true,
    );
    group.add(_core);

    group.add(SceneKit.mesh(
      three.SphereGeometry(0.82, 18, 14),
      color: Palette.sceneInk,
      wireframe: true,
      opacity: 0.24,
    ));

    for (var i = 0; i < 3; i++) {
      final ring = SceneKit.circle(
        1.5 + i * 0.8,
        color: i == 0 ? Palette.sceneAccent : Palette.sceneInk,
        opacity: i == 0 ? 0.4 : 0.16,
        segments: 128,
      );
      final tilt = three.Group()
        ..rotation.x = 0.5 + i * 0.55
        ..rotation.y = i * 0.7
        ..rotation.z = i * 0.2;
      tilt.add(ring);
      _rings.add(ring);
      group.add(tilt);
    }

    final beam = SceneKit.lines(
      [
        three.Vector3(0, -12, 0),
        three.Vector3(0, 12, 0),
      ],
      color: Palette.sceneAccent,
      opacity: 0.1,
      additive: true,
    );
    group.add(beam);

    final random = math.Random(67);
    final halo = <three.Vector3>[];
    for (var i = 0; i < 520; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final b = (random.nextDouble() - 0.5) * math.pi;
      final r = 0.9 + math.pow(random.nextDouble(), 0.6) * 5.4;
      halo.add(three.Vector3(
        math.cos(a) * math.cos(b) * r,
        math.sin(b) * r,
        math.sin(a) * math.cos(b) * r,
      ));
    }
    _halo = SceneKit.points(
      halo,
      color: Palette.sceneAccent,
      size: 0.05,
      opacity: 0.42,
    );
    group.add(_halo);
  }

  @override
  late final three.Object3D group;
  late final three.Mesh _core;
  late final three.Points _halo;
  final List<three.LineLoop> _rings = [];

  @override
  void update(double time, double local) {
    final pulse = 1 + math.sin(time * 1.4) * 0.07;
    _core.scale.setValues(pulse, pulse, pulse);
    _halo.rotation.y = time * 0.05;
    _halo.rotation.x = math.sin(time * 0.12) * 0.2;
    for (var i = 0; i < _rings.length; i++) {
      _rings[i].rotation.z = time * (0.12 + i * 0.05) * (i.isEven ? 1 : -1);
    }
  }
}
