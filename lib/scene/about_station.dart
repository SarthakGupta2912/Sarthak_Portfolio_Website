import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../core/palette.dart';
import 'scene_kit.dart';
import 'station.dart';

class AboutStation implements SceneStation {
  AboutStation() {
    group = SceneKit.group()..position.setValues(0, 0.2, -30);

    final random = math.Random(11);
    final nodes = <three.Vector3>[];
    for (var i = 0; i < 54; i++) {
      nodes.add(three.Vector3(
        (random.nextDouble() - 0.5) * 15.5,
        (random.nextDouble() - 0.5) * 9.4,
        (random.nextDouble() - 0.5) * 4.6,
      ));
    }

    final connections = <three.Vector3>[];
    var edges = 0;
    for (var i = 0; i < nodes.length && edges < 92; i++) {
      for (var j = i + 1; j < nodes.length && edges < 92; j++) {
        if (nodes[i].distanceTo(nodes[j]) < 3.15) {
          connections
            ..add(nodes[i])
            ..add(nodes[j]);
          edges++;
        }
      }
    }

    _lines = SceneKit.lines(
      connections,
      color: 0x44521F,
      opacity: 0.34,
      additive: true,
    );
    group.add(_lines);

    _nodes = SceneKit.points(
      nodes,
      color: Palette.sceneInk,
      size: 0.075,
      opacity: 0.62,
      additive: false,
    );
    group.add(_nodes);

    final hot = <three.Vector3>[];
    for (var i = 0; i < nodes.length; i += 9) {
      hot.add(nodes[i]);
    }
    _hot = SceneKit.points(
      hot,
      color: Palette.sceneAccent,
      size: 0.14,
      opacity: 1,
    );
    group.add(_hot);

    _spine = SceneKit.lines(
      [
        three.Vector3(0, 4.5, 0),
        three.Vector3(0, -4.5, 0),
      ],
      color: Palette.sceneAccent,
      opacity: 0.22,
      additive: true,
    );
    group.add(_spine);

    const spineY = [3.5, 0.0, -3.5];
    for (var i = 0; i < spineY.length; i++) {
      final node = three.Group()
        ..position.setValues(0, spineY[i], 0);
      node.add(SceneKit.mesh(
        three.SphereGeometry(0.11, 14, 12),
        color: Palette.sceneAccent,
        additive: true,
      ));
      final ring = SceneKit.circle(
        0.5 + i * 0.12,
        color: Palette.sceneAccent,
        opacity: 0.5,
        segments: 64,
      )
        ..rotation.x = math.pi / 2;
      node.add(ring);
      _rings.add(ring);
      group.add(node);
    }

    final motes = <three.Vector3>[];
    for (var i = 0; i < 220; i++) {
      motes.add(three.Vector3(
        (random.nextDouble() - 0.5) * 20,
        (random.nextDouble() - 0.5) * 13,
        (random.nextDouble() - 0.5) * 9 - 2,
      ));
    }
    _motes = SceneKit.points(
      motes,
      color: Palette.sceneInk,
      size: 0.04,
      opacity: 0.28,
    );
    group.add(_motes);
  }

  @override
  late final three.Object3D group;
  late final three.LineSegments _lines;
  late final three.Points _nodes;
  late final three.Points _hot;
  late final three.Points _motes;
  late final three.LineSegments _spine;
  final List<three.LineLoop> _rings = [];

  @override
  void update(double time, double local) {
    group.rotation.y = -0.1 + math.sin(time * 0.12) * 0.12;
    group.rotation.x = math.sin(time * 0.08) * 0.02;
    for (var i = 0; i < _rings.length; i++) {
      _rings[i].rotation.z = time * (0.22 + i * 0.07);
    }
    final nodesMaterial = _nodes.material;
    if (nodesMaterial is three.PointsMaterial) {
      nodesMaterial.size = 0.075 + math.sin(time * 1.6) * 0.012;
    }
    final hotMaterial = _hot.material;
    if (hotMaterial is three.PointsMaterial) {
      hotMaterial.size = 0.14 + math.sin(time * 2.1 + 1) * 0.025;
    }
  }
}
