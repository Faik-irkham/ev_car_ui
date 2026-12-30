import 'package:vector_math/vector_math.dart';

import 'car_hood_swing.dart';
import 'car_part.dart';

/// Titik sentuh yang menempel pada badan mobil. Sumbu X ke sisi kiri mobil,
/// Y ke atas, dan Z ke depan.
class CarHotspot {
  const CarHotspot(this.part, this._point, this._facing);

  static const all = [
    CarHotspot(CarPart.lights, (0.66, 0.66, 2.16), (0.3, 0.2, 1)),
    CarHotspot(CarPart.hood, (0, 0.84, 1.75), (0, 0.6, 1)),
    CarHotspot(CarPart.cabin, (0.45, 1.1, 0.15), (0.5, 1, 0)),
    CarHotspot(CarPart.tires, (1.12, 0.38, 1.48), (1, 0, 0)),
    CarHotspot(CarPart.doors, (1.08, 0.66, 0.05), (1, 0, 0)),
    CarHotspot(CarPart.power, (0.5, 0.72, -2.02), (0.2, 0.2, -1)),
  ];

  final CarPart part;
  final (double, double, double) _point;
  final (double, double, double) _facing;

  /// Lampu depan menempel pada kap, jadi ikut terangkat.
  bool get _isOnHood => part == CarPart.hood || part == CarPart.lights;

  /// Letaknya di sisi mobil yang menghadap kamera, atau null kalau bagiannya
  /// membelakangi kamera. [hood] adalah bukaan kap, 0 sampai 1.
  Vector3? visiblePoint(Vector3 eye, {required double hood}) {
    final side = eye.x < 0 ? -1.0 : 1.0;
    final point = Vector3(_point.$1 * side, _point.$2, _point.$3);
    final facing = Vector3(_facing.$1 * side, _facing.$2, _facing.$3);
    if (facing.dot(eye - point) <= 0) return null;
    return _isOnHood ? CarHoodSwing(hood).placeOnCar(point) : point;
  }
}
