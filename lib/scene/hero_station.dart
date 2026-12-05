import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../core/palette.dart';
import '../core/quality.dart';
import 'scene_kit.dart';
import 'station.dart';

class HeroStation implements SceneStation {
  HeroStation({
    required List<three.Vector3> word,
    required QualityProfile profile,
  }) {
    group = SceneKit.group()..position.setValues(0, 4.1, 0);

    final ink = <three.Vector3>[];
    final accent = <three.Vector3>[];
    for (var i = 0; i < word.length; i++) {
      if (i % 7 == 0) {
        accent.add(word[i]);
      } else {
        ink.add(word[i]);
      }
    }

    _ink = SceneKit.points(
      ink,
      color: Palette.sceneInk,
      size: 0.052,
      opacity: 0.94,
    );
    _accent = SceneKit.points(
      accent,
      color: Palette.sceneAccent,
      size: 0.075,
      opacity: 1,
    );
    group.add(_ink);
    group.add(_accent);

    _ringA = SceneKit.circle(
      8.6,
      color: Palette.sceneAccent,
      opacity: 0.14,
      segments: 192,
    )
      ..position.setValues(0, 0, -1.4)
      ..rotation.x = 0.16
      ..rotation.y = -0.12;
    _ringB = SceneKit.circle(
      6.2,
      color: Palette.sceneInk,
      opacity: 0.08,
      segments: 160,
    )
      ..position.setValues(0, 0, -0.8)
      ..rotation.x = -0.4
      ..rotation.z = 0.2;
    group.add(_ringA);
    group.add(_ringB);

    final random = math.Random(5);
    final motes = <three.Vector3>[];
    for (var i = 0; i < 520; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final r = 6.5 + random.nextDouble() * 5.5;
      motes.add(three.Vector3(
        math.cos(a) * r,
        (random.nextDouble() - 0.5) * 5.2,
        -2 - random.nextDouble() * 6,
      ));
    }
    _motes = SceneKit.points(
      motes,
      color: Palette.sceneAccent,
      size: 0.045,
      opacity: 0.35,
    );
    group.add(_motes);

    applyProfile(profile);
  }

  @override
  late final three.Object3D group;
  late final three.Points _ink;
  late final three.Points _accent;
  late final three.Points _motes;
  late final three.LineLoop _ringA;
  late final three.LineLoop _ringB;

  void applyProfile(QualityProfile profile) {
    SceneKit.setDrawRange(
      _ink.geometry!,
      SceneKit.countOf(_ink.geometry!),
      profile.heroPoints,
    );
    SceneKit.setDrawRange(
      _accent.geometry!,
      SceneKit.countOf(_accent.geometry!),
      profile.accentPoints,
    );
    SceneKit.setDrawRange(
      _motes.geometry!,
      SceneKit.countOf(_motes.geometry!),
      (profile.dustPoints * 0.18).round(),
    );
  }

  @override
  void update(double time, double local) {
    group.rotation.y = math.sin(time * 0.13) * 0.055;
    group.rotation.x = math.sin(time * 0.09) * 0.018;
    _ringA.rotation.z = time * 0.035;
    _ringB.rotation.z = -time * 0.05;
    _ringA.rotation.y = -0.12 + math.sin(time * 0.2) * 0.06;
  }
}
