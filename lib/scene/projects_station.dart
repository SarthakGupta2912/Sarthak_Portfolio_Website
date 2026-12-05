import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../content/content.dart';
import '../core/palette.dart';
import 'scene_kit.dart';
import 'station.dart';

class ProjectsStation implements SceneStation {
  ProjectsStation() {
    group = SceneKit.group()..position.setValues(0, 0, -58);

    final random = math.Random(23);
    final grid = <three.Vector3>[];
    for (var i = -5; i <= 5; i++) {
      grid
        ..add(three.Vector3(-18, -2.62, i * 2.0))
        ..add(three.Vector3(18, -2.62, i * 2.0));
    }
    for (var i = -9; i <= 9; i++) {
      grid
        ..add(three.Vector3(i * 2.0, -2.62, -10))
        ..add(three.Vector3(i * 2.0, -2.62, 10));
    }
    _grid = SceneKit.lines(grid, color: 0x23231D, opacity: 0.5);
    group.add(_grid);

    final projects = PortfolioContent.projects;
    for (var i = 0; i < projects.length; i++) {
      final project = projects[i];
      final height = project.monolithHeight;
      final x = -6.6 + i * 4.4;
      final z = [0.0, -1.1, 0.5, -0.4][i];
      final centerY = -2.5 + height / 2;
      final monolith = three.Group()
        ..position.setValues(x, centerY, z);

      final geometry = three.BoxGeometry(1.9, height, 1.4);
      monolith.add(SceneKit.mesh(geometry, color: 0x070807));
      monolith.add(SceneKit.edges(
        geometry,
        color: project.accent.toARGB32() & 0xFFFFFF,
        opacity: 0.82,
      ));

      final spine = SceneKit.mesh(
        three.BoxGeometry(0.028, height * 0.62, 0.028),
        color: project.accent.toARGB32() & 0xFFFFFF,
        additive: true,
        opacity: 0.9,
      )..position.setValues(0, 0, 0.712);
      monolith.add(spine);
      _spines.add(spine);

      final top = SceneKit.points(
        [three.Vector3(0, height / 2 + 0.24, 0)],
        color: project.accent.toARGB32() & 0xFFFFFF,
        size: 0.2,
        opacity: 1,
      );
      monolith.add(top);

      final base = SceneKit.circle(
        1.05,
        color: project.accent.toARGB32() & 0xFFFFFF,
        opacity: 0.3,
        segments: 64,
      )
        ..rotation.x = math.pi / 2
        ..position.setValues(x, -2.58, z);
      group.add(base);

      _monoliths.add(monolith);
      _baseY.add(centerY);
      group.add(monolith);
    }

    final motes = <three.Vector3>[];
    for (var i = 0; i < 190; i++) {
      motes.add(three.Vector3(
        (random.nextDouble() - 0.5) * 26,
        (random.nextDouble() - 0.5) * 12,
        (random.nextDouble() - 0.5) * 14,
      ));
    }
    _motes = SceneKit.points(
      motes,
      color: Palette.sceneInk,
      size: 0.04,
      opacity: 0.22,
    );
    group.add(_motes);
  }

  @override
  late final three.Object3D group;
  late final three.LineSegments _grid;
  late final three.Points _motes;
  final List<three.Group> _monoliths = [];
  final List<three.Mesh> _spines = [];
  final List<double> _baseY = [];

  @override
  void update(double time, double local) {
    group.rotation.y = math.sin(time * 0.09) * 0.045;
    for (var i = 0; i < _monoliths.length; i++) {
      _monoliths[i].position.y =
          _baseY[i] + math.sin(time * 0.62 + i * 1.7) * 0.11;
    }
    for (var i = 0; i < _spines.length; i++) {
      final material = _spines[i].material;
      if (material is three.MeshBasicMaterial) {
        material.opacity = 0.65 + math.sin(time * 1.5 + i) * 0.28;
      }
    }
  }
}
