import 'package:three_js/three_js.dart' as three;

abstract class SceneStation {
  three.Object3D get group;
  void update(double time, double local);
}
