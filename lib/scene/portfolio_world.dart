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
    final position = SceneKit.lerp(
      _cameraPositions[index],
      _cameraPositions[index + 1],
      blend,
    );
    final look = SceneKit.lerp(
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

    final heroScale = portrait ? 0.46 : (aspect < 1.2 ? 0.74 : 1.0);
    _hero.group.scale.setValues(heroScale, heroScale, heroScale);

    _hero.update(_time, _local(raw, 0));
    _about.update(_time, _local(raw, 1));
    _projects.update(_time, _local(raw, 2));
    _skills.update(_time, _local(raw, 3));
    _chess.update(_time, _local(raw, 4));
    _contact.update(_time, _local(raw, 5));
    _dust.update(_time);
  }

  double _local(double raw, int station) {
    return (raw - station).clamp(-1.0, 1.0);
  }
}
