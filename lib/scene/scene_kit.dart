import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

/// Small helpers that keep the station files focused on composition.
abstract final class SceneKit {
  static three.BufferGeometry geometryFrom(List<three.Vector3> points) {
    final values = <double>[];
    for (final p in points) {
      values
        ..add(p.x)
        ..add(p.y)
        ..add(p.z);
    }
    final geometry = three.BufferGeometry();
    geometry.setAttribute(
      three.Attribute.position,
      three.Float32BufferAttribute.fromList(values, 3),
    );
    return geometry;
  }

  static three.Points points(
    List<three.Vector3> positions, {
    required int color,
    double size = 0.05,
    double opacity = 0.9,
    bool additive = true,
  }) {
    final material = three.PointsMaterial({
      three.MaterialProperty.color: color,
      three.MaterialProperty.size: size,
      three.MaterialProperty.sizeAttenuation: true,
      three.MaterialProperty.transparent: true,
      three.MaterialProperty.opacity: opacity,
      three.MaterialProperty.depthWrite: false,
      three.MaterialProperty.blending:
          additive ? three.AdditiveBlending : three.NormalBlending,
    });
    return three.Points(geometryFrom(positions), material);
  }

  static three.LineSegments lines(
    List<three.Vector3> positions, {
    required int color,
    double opacity = 0.35,
    bool additive = false,
  }) {
    final material = three.LineBasicMaterial({
      three.MaterialProperty.color: color,
      three.MaterialProperty.transparent: true,
      three.MaterialProperty.opacity: opacity,
      three.MaterialProperty.depthWrite: false,
      three.MaterialProperty.blending:
          additive ? three.AdditiveBlending : three.NormalBlending,
    });
    return three.LineSegments(geometryFrom(positions), material);
  }

  static three.LineLoop circle(
    double radius, {
    required int color,
    int segments = 128,
    double opacity = 0.4,
  }) {
    final points = <three.Vector3>[];
    for (var i = 0; i < segments; i++) {
      final a = i / segments * math.pi * 2;
      points.add(three.Vector3(
        math.cos(a) * radius,
        math.sin(a) * radius,
        0,
      ));
    }
    final material = three.LineBasicMaterial({
      three.MaterialProperty.color: color,
      three.MaterialProperty.transparent: true,
      three.MaterialProperty.opacity: opacity,
      three.MaterialProperty.depthWrite: false,
    });
    return three.LineLoop(geometryFrom(points), material);
  }

  static three.Mesh mesh(
    three.BufferGeometry geometry, {
    required int color,
    double opacity = 1,
    bool wireframe = false,
    bool additive = false,
    int side = three.FrontSide,
  }) {
    final material = three.MeshBasicMaterial({
      three.MaterialProperty.color: color,
      three.MaterialProperty.transparent: opacity < 1,
      three.MaterialProperty.opacity: opacity,
      three.MaterialProperty.wireframe: wireframe,
      three.MaterialProperty.side: side,
      three.MaterialProperty.depthWrite: opacity >= 1,
      three.MaterialProperty.blending:
          additive ? three.AdditiveBlending : three.NormalBlending,
    });
    return three.Mesh(geometry, material);
  }

  static three.LineSegments edges(
    three.BufferGeometry geometry, {
    required int color,
    double opacity = 0.7,
  }) {
    final material = three.LineBasicMaterial({
      three.MaterialProperty.color: color,
      three.MaterialProperty.transparent: true,
      three.MaterialProperty.opacity: opacity,
      three.MaterialProperty.depthWrite: false,
    });
    return three.LineSegments(three.EdgesGeometry(geometry, 1), material);
  }

  static three.Group group() => three.Group();

  static double smoothstep(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  static three.Vector3 lerp(
    three.Vector3 a,
    three.Vector3 b,
    double t,
  ) {
    return three.Vector3(
      a.x + (b.x - a.x) * t,
      a.y + (b.y - a.y) * t,
      a.z + (b.z - a.z) * t,
    );
  }

  static void lerpInto(
    three.Vector3 out,
    three.Vector3 a,
    three.Vector3 b,
    double t,
  ) {
    out.setValues(
      a.x + (b.x - a.x) * t,
      a.y + (b.y - a.y) * t,
      a.z + (b.z - a.z) * t,
    );
  }

  static void setDrawRange(
    three.BufferGeometry geometry,
    int available,
    int wanted,
  ) {
    geometry.setDrawRange(0, wanted.clamp(0, available));
  }

  static int countOf(three.BufferGeometry geometry) {
    final attribute = geometry.attributes['position'];
    final count = attribute?.count;
    return count is int ? count : 0;
  }
}
