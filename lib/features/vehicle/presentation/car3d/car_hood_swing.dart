import 'dart:math' as math;

import 'package:flutter/animation.dart' show Curves;
import 'package:vector_math/vector_math.dart';

/// Ayunan kap depan pada bukaan 0 sampai 1. Hidungnya terangkat, sedangkan
/// engselnya di pangkal kaca depan tetap di tempat.
///
/// Memakai sumbu model: Y ke belakang mobil dan Z ke atas. Titik asal kap ada
/// di hidung mobil, jadi selain diputar kapnya juga harus digeser.
class CarHoodSwing {
  CarHoodSwing(double openness)
    : angle = -Curves.easeInOut.transform(openness) * _openRadians;

  static const _openRadians = 0.9;
  static const hingeY = 0.88;
  static const hingeZ = 0.62;

  /// Titik asal kap, dalam sumbu mobil.
  static const _originY = 0.176;
  static const _originZ = 2.379;

  /// Putaran terhadap sumbu X.
  final double angle;

  Vector3 get offset =>
      Vector3(0, hingeY, hingeZ) - _rotated(Vector3(0, hingeY, hingeZ));

  /// Letak akhir sebuah titik pada kap.
  Vector3 place(Vector3 point) => _rotated(point) + offset;

  /// Sama seperti [place], untuk titik dalam sumbu mobil: Y ke atas dan Z ke
  /// depan.
  Vector3 placeOnCar(Vector3 point) {
    final placed = place(
      Vector3(point.x, _originZ - point.z, point.y - _originY),
    );
    return Vector3(placed.x, placed.z + _originY, _originZ - placed.y);
  }

  Vector3 _rotated(Vector3 point) => Vector3(
    point.x,
    point.y * math.cos(angle) - point.z * math.sin(angle),
    point.y * math.sin(angle) + point.z * math.cos(angle),
  );
}
