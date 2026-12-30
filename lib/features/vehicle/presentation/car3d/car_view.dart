import 'dart:math' as math;

import 'package:vector_math/vector_math.dart';

import 'car_part.dart';

/// Posisi kamera terhadap mobil. Sudut dalam radian, jarak dalam meter.
/// [yaw] nol berarti tepat di depan mobil, positif ke sisi kirinya.
class CarView {
  const CarView({
    required this.yaw,
    required this.pitch,
    required this.distance,
    required this.targetX,
    required this.targetY,
    required this.targetZ,
  });

  factory CarView.of(CarPart? part) => switch (part) {
    null => overview,
    // Dari samping depan, supaya jalan yang disorot ikut terlihat.
    CarPart.lights => _degrees(52, 15, 5.6, (0.2, 0.45, 2.2)),
    CarPart.cabin => _degrees(66, 30, 5.4, (0.3, 0.65, 0.3)),
    CarPart.tires => _degrees(62, 6, 4.4, (0.9, 0.45, 1.1)),
    // Cukup tinggi untuk melihat isi bagasi depan.
    CarPart.hood => _degrees(50, 24, 5, (0.4, 0.75, 1.2)),
    CarPart.doors => _degrees(76, 9, 5.8, (0.4, 0.6, 0.1)),
    CarPart.power => _degrees(146, 13, 5, (0, 0.6, -1)),
  };

  static final overview = _degrees(36, 8, 6.3, (0, 0.5, 0));

  /// Rendah di tepi jalan, tempat kamera menunggu mobil datang.
  static final roadside = _degrees(16, 4, 7.4, (0, 0.6, 0));

  static CarView _degrees(
    double yaw,
    double pitch,
    double distance,
    (double, double, double) target,
  ) => CarView(
    yaw: yaw * degrees2Radians,
    pitch: pitch * degrees2Radians,
    distance: distance,
    targetX: target.$1,
    targetY: target.$2,
    targetZ: target.$3,
  );

  final double yaw;
  final double pitch;
  final double distance;
  final double targetX;
  final double targetY;
  final double targetZ;

  Vector3 get target => Vector3(targetX, targetY, targetZ);

  Vector3 get eye {
    final flat = distance * math.cos(pitch);
    return target +
        Vector3(
          flat * math.sin(yaw),
          distance * math.sin(pitch),
          flat * math.cos(yaw),
        );
  }

  CarView withYaw(double yaw) => CarView(
    yaw: yaw,
    pitch: pitch,
    distance: distance,
    targetX: targetX,
    targetY: targetY,
    targetZ: targetZ,
  );

  static CarView lerp(CarView a, CarView b, double t) {
    double mix(double from, double to) => from + (to - from) * t;
    return CarView(
      yaw: mix(a.yaw, b.yaw),
      pitch: mix(a.pitch, b.pitch),
      distance: mix(a.distance, b.distance),
      targetX: mix(a.targetX, b.targetX),
      targetY: mix(a.targetY, b.targetY),
      targetZ: mix(a.targetZ, b.targetZ),
    );
  }
}
