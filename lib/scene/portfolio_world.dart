import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../core/portfolio_controller.dart';
import '../core/quality.dart';
import 'about_station.dart';
import 'chess_station.dart';
import 'contact_station.dart';
import 'dust_field.dart';
import 'hero_station.dart';
import 'projects_station.dart';
import 'scene_kit.dart';
import 'skills_station.dart';

/// Builds and animates the persistent world. All six stations exist at once;
/// the camera travels between them along Z.
class PortfolioWorld {
  PortfolioWorld({
    required three.Scene scene,
    required this.camera,
    required this.controller,
    required QualityProfile profile,
    required List<three.Vector3> heroWord,
  }) {
    _dust = DustField(count: 4000);
    _hero = HeroStation(word: heroWord, profile: profile);
    _about = AboutStation();
    _projects = ProjectsStation();
    _skills = SkillsStation();
    _chess = ChessStation();
    _contact = ContactStation();

    scene.add(_dust.group);
    scene.add(_hero.group);
    scene.add(_about.group);
    scene.add(_projects.group);
    scene.add(_skills.group);
    scene.add(_chess.group);
    scene.add(_contact.group);

    applyProfile(profile);
  }

  final three.PerspectiveCamera camera;
  final PortfolioController controller;

  late final DustField _dust;
  late final HeroStation _hero;
  late final AboutStation _about;
  late final ProjectsStation _projects;
  late final SkillsStation _skills;
  late final ChessStation _chess;
  late final ContactStation _contact;

  double _time = 0;

  final three.Vector3 _cameraPosition = three.Vector3();
  final three.Vector3 _lookTarget = three.Vector3();

  /// Fog far is 62; anything further is already background. These conservative
  /// margins keep transitions invisible while skipping five-sixths of the draw
  /// calls in a normal view.
  static const double _cullAhead = 63;
  static const double _cullBehind = 8;

  bool _visibleAt(double cameraZ, double centerZ, double radius) {
    final relative = cameraZ - centerZ;
    return relative >= -_cullBehind - radius * 0.5 &&
        relative <= _cullAhead + radius * 0.4;
  }

  final List<three.Vector3> _cameraPositions = [
    three.Vector3(0, 0.75, 12.5),
    three.Vector3(-7.2, 1.7, -18),
    three.Vector3(0, 0.55, -46),
    three.Vector3(6.2, 2.05, -74),
    three.Vector3(0, 5.3, -100.5),
    three.Vector3(0, 0.7, -126),
  ];

  final List<three.Vector3> _lookPositions = [
    three.Vector3(0, 0.5, 0),
    three.Vector3(0, 0.1, -29),
    three.Vector3(0, 0.65, -58),
    three.Vector3(0, 0.45, -88),
    three.Vector3(0, -0.9, -112),
    three.Vector3(0, 0.6, -142),
  ];

  void applyProfile(QualityProfile profile) {
    _hero.applyProfile(profile);
    _dust.applyProfile(profile);
  }

  void update(double dt) {
    if (dt <= 0) return;
    _time += math.min(dt, 0.1);

    final raw = controller.progress * PortfolioController.stationGaps;
    final index = raw.floor().clamp(0, PortfolioController.stationGaps - 1);
    final blend = SceneKit.smoothstep(raw - index);
    final position = _cameraPosition;
    final look = _lookTarget;
    SceneKit.lerpInto(
      position,
      _cameraPositions[index],
      _cameraPositions[index + 1],
      blend,
    );
    SceneKit.lerpInto(
      look,
      _lookPositions[index],
      _lookPositions[index + 1],
      blend,
    );

    final aspect = camera.aspect;
    final portrait = aspect < 0.82;
    if (index == 0) {
      position.z += portrait ? 6.8 : 0.0;
      position.y += portrait ? 0.15 : 0.0;
    }

    if (!controller.reduceMotion) {
      position.x += controller.pointerX * 0.55;
      position.y -= controller.pointerY * 0.3;
      position.x += math.sin(_time * 0.21) * 0.08;
      position.y += math.cos(_time * 0.17) * 0.055;
    }

    camera.position.setValues(position.x, position.y, position.z);
    camera.lookAt(look);

    final cameraZ = position.z;
    final heroVisible = _visibleAt(cameraZ, 0, 12);
    final aboutVisible = _visibleAt(cameraZ, -30, 11);
    final projectsVisible = _visibleAt(cameraZ, -58, 13);
    final skillsVisible = _visibleAt(cameraZ, -88, 11);
    final chessVisible = _visibleAt(cameraZ, -112, 9);
    final contactVisible = _visibleAt(cameraZ, -142, 9);

    _hero.group.visible = heroVisible;
    _about.group.visible = aboutVisible;
    _projects.group.visible = projectsVisible;
    _skills.group.visible = skillsVisible;
    _chess.group.visible = chessVisible;
    _contact.group.visible = contactVisible;

    if (heroVisible) {
      // Portrait hero layouts stack the headline across the middle of the
      // screen, so the particle name moves down into the empty lower zone
      // (below the buttons/hint row) instead of sitting behind the text.
      // The scale tracks aspect so the word always fits the narrow width.
      final heroScale = portrait
          ? math.min(0.5, aspect * 0.95)
          : (aspect < 1.2 ? 0.74 : 1.0);
      _hero.group.scale.setValues(heroScale, heroScale, heroScale);
      _hero.group.position.y = portrait ? -2.6 : 4.1;
      _hero.update(_time, _local(raw, 0));
    }
    if (aboutVisible) _about.update(_time, _local(raw, 1));
    if (projectsVisible) _projects.update(_time, _local(raw, 2));
    if (skillsVisible) _skills.update(_time, _local(raw, 3));
    if (chessVisible) {
      // Portrait stacks the copy across the top, so drop and shrink the
      // board into the free lower area instead of centering it behind
      // the paragraph and tags. The scale tracks aspect (the board
      // overflows the narrow horizontal FOV otherwise) and very narrow
      // viewports drop it further, clear of the stacked copy.
      if (portrait) {
        final chessScale = math.min(0.85, math.max(0.45, aspect * 1.05));
        _chess.group.scale.setValues(chessScale, chessScale, chessScale);
        final drop = (0.75 - aspect).clamp(0.0, 0.4) * 3.5;
        _chess.group.position.y = -3.6 - drop;
      } else {
        _chess.group.scale.setValues(1, 1, 1);
        _chess.group.position.y = -0.8;
      }
      _chess.update(_time, _local(raw, 4));
    }
    if (contactVisible) _contact.update(_time, _local(raw, 5));
    _dust.update(_time);
  }

  double _local(double raw, int station) {
    return (raw - station).clamp(-1.0, 1.0);
  }
}
