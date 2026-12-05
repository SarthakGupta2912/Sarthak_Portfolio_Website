import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../core/palette.dart';
import '../core/quality.dart';
import 'scene_kit.dart';

/// A single static dust field spanning the whole camera corridor. Because the
/// stations are laid out along Z, the same field gives every view depth.
class DustField {
  DustField({int count = 4000}) {
    final random = math.Random(101);
    final ink = <three.Vector3>[];
    final accent = <three.Vector3>[];
    for (var i = 0; i < count; i++) {
      final point = three.Vector3(
        (random.nextDouble() - 0.5) * 52,
        (random.nextDouble() - 0.5) * 28,
        12 - random.nextDouble() * 168,
      );
      if (i % 6 == 0) {
        accent.add(point);
      } else {
        ink.add(point);
      }
    }
    _ink = SceneKit.points(
      ink,
      color: Palette.sceneInk,
      size: 0.042,
      opacity: 0.34,
    );
    _accent = SceneKit.points(
      accent,
      color: Palette.sceneAccent,
      size: 0.06,
      opacity: 0.42,
    );
    group = SceneKit.group();
    group.add(_ink);
    group.add(_accent);

    final ticks = <three.Vector3>[];
    for (var z = 6.0; z > -152; z -= 4.5) {
      ticks
        ..add(three.Vector3(-3.2, -5.6, z))
        ..add(three.Vector3(3.2, -5.6, z));
    }
    group.add(SceneKit.lines(ticks, color: 0x24241E, opacity: 0.4));
  }

  late final three.Group group;
  late final three.Points _ink;
  late final three.Points _accent;

  void applyProfile(QualityProfile profile) {
    final inkShare = (profile.dustPoints * 0.82).round();
    final accentShare = (profile.dustPoints * 0.18).round();
    SceneKit.setDrawRange(
      _ink.geometry!,
      SceneKit.countOf(_ink.geometry!),
      inkShare,
    );
    SceneKit.setDrawRange(
      _accent.geometry!,
      SceneKit.countOf(_accent.geometry!),
      accentShare,
    );
  }

  void update(double time) {
    group.position.y = math.sin(time * 0.07) * 0.25;
    group.rotation.z = math.sin(time * 0.04) * 0.006;
  }
}
