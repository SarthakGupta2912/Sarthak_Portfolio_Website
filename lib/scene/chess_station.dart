import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../core/palette.dart';
import 'scene_kit.dart';
import 'station.dart';

class ChessStation implements SceneStation {
  ChessStation() {
    group = SceneKit.group()
      ..position.setValues(0, -0.8, -112)
      ..rotation.y = -0.16;

    const square = 0.92;
    const span = square * 8;
    const origin = -span / 2 + square / 2;

    group.add(
      SceneKit.mesh(
        three.BoxGeometry(span + 0.55, 0.16, span + 0.55),
        color: 0x080907,
      )..position.y = -0.11,
    );

    final tileMaterial = three.MeshBasicMaterial({
      three.MaterialProperty.color: 0x12140F,
    });
    final tiles =
        three.InstancedMesh(
          three.BoxGeometry(square * 0.985, 0.03, square * 0.985),
          tileMaterial,
          32,
        )..frustumCulled = false;
    var tileIndex = 0;
    final tileMatrix = three.Matrix4();
    for (var row = 0; row < 8; row++) {
      for (var col = 0; col < 8; col++) {
        if ((row + col).isOdd) continue;
        tileMatrix.makeTranslation(
          origin + col * square,
          0.02,
          origin + row * square,
        );
        tiles.setMatrixAt(tileIndex++, tileMatrix);
      }
    }
    tiles.instanceMatrix?.needsUpdate = true;
    group.add(tiles);

    final grid = <three.Vector3>[];
    for (var i = 0; i <= 8; i++) {
      final p = origin - square / 2 + i * square;
      grid
        ..add(three.Vector3(p, 0.04, origin - square / 2))
        ..add(three.Vector3(p, 0.04, origin - square / 2 + span))
        ..add(three.Vector3(origin - square / 2, 0.04, p))
        ..add(three.Vector3(origin - square / 2 + span, 0.04, p));
    }
    group.add(SceneKit.lines(grid, color: 0x3A3D2C, opacity: 0.55));

    final outerRing = SceneKit.circle(
      5.55,
      color: Palette.sceneAccent,
      opacity: 0.16,
      segments: 160,
    )
      ..rotation.x = math.pi / 2
      ..position.y = -0.02;
    group.add(outerRing);

    _pieces = [
      _piece(origin - square, origin + square * 2, 0.62, 0),
      _piece(origin + square * 2, origin + square, 0.94, 1),
      _piece(origin + square * 4, origin - square, 0.78, 2),
      _piece(origin + square * 3, origin - square * 2, 1.22, 3),
      _piece(origin + square, origin - square * 3, 1.05, 4),
      _piece(origin + square * 5, origin + square * 3, 0.6, 0),
    ];
    for (final piece in _pieces) {
      group.add(piece);
    }

    _glow = SceneKit.mesh(
      three.PlaneGeometry(square * 0.92, square * 0.92),
      color: Palette.sceneAccent,
      opacity: 0.2,
      additive: true,
    )
      ..rotation.x = -math.pi / 2
      ..position.setValues(origin + square * 2, 0.055, origin + square);
    group.add(_glow);

    _signal = SceneKit.points(
      [three.Vector3(origin + square * 2, 2.6, origin + square)],
      color: Palette.sceneAccent,
      size: 0.18,
      opacity: 0.9,
    );
    group.add(_signal);

    final motes = <three.Vector3>[];
    final random = math.Random(53);
    for (var i = 0; i < 160; i++) {
      motes.add(three.Vector3(
        (random.nextDouble() - 0.5) * 18,
        0.4 + random.nextDouble() * 8,
        (random.nextDouble() - 0.5) * 18,
      ));
    }
    _motes = SceneKit.points(
      motes,
      color: Palette.sceneInk,
      size: 0.035,
      opacity: 0.22,
    );
    group.add(_motes);
  }

  @override
  late final three.Object3D group;
  late final three.Points _signal;
  late final three.Points _motes;
  late final three.Mesh _glow;
  late final List<three.Group> _pieces;

  three.Group _piece(double x, double z, double height, int style) {
    final piece = three.Group()..position.setValues(x, 0.04, z);
    final body = switch (style) {
      1 => three.ConeGeometry(0.17, height, 12),
      2 => three.CylinderGeometry(0.07, 0.15, height, 12),
      3 => three.CylinderGeometry(0.14, 0.22, height, 12),
      4 => three.CylinderGeometry(0.11, 0.2, height, 12),
      _ => three.CylinderGeometry(0.1, 0.17, height, 12),
    };
    final bodyMesh = SceneKit.mesh(body, color: 0x0A0B08)
      ..position.y = height / 2;
    piece.add(bodyMesh);
    piece.add(
      SceneKit.edges(body, color: Palette.sceneInk, opacity: 0.62)
        ..position.y = height / 2,
    );

    final headGeometry = three.SphereGeometry(0.105, 12, 10);
    piece.add(
      SceneKit.mesh(headGeometry, color: 0x0A0B08)
        ..position.y = height + 0.06,
    );
    piece.add(
      SceneKit.edges(headGeometry, color: Palette.sceneInk, opacity: 0.55)
        ..position.y = height + 0.06,
    );
    return piece;
  }

  @override
  void update(double time, double local) {
    group.rotation.y = -0.16 + math.sin(time * 0.1) * 0.05;
    for (var i = 0; i < _pieces.length; i++) {
      _pieces[i].position.y = 0.04 + math.sin(time * 0.9 + i * 1.3) * 0.025;
    }
    final glowMaterial = _glow.material;
    if (glowMaterial is three.MeshBasicMaterial) {
      glowMaterial.opacity = 0.12 + (math.sin(time * 1.8) + 1) * 0.06;
    }
    _signal.position.y = math.sin(time * 0.8) * 0.18;
  }
}
