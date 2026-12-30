import 'dart:math' as math;

import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_camera_rig.dart';
import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_part.dart';
import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CarCameraRig rig;

  setUp(() => rig = CarCameraRig(CarView.overview));

  void run(double seconds) {
    for (var time = 0.0; time < seconds; time += 1 / 60) {
      rig.tick(1 / 60);
    }
  }

  test('geseran langsung memutar tanpa menggerakkan kamera sendiri', () {
    rig.rotateBy(0.5);
    expect(rig.view.yaw, closeTo(CarView.overview.yaw + 0.5, 1e-9));
    expect(rig.isMoving, isFalse);
  });

  test('meluncur setelah dilepas lalu berhenti', () {
    rig.fling(4);
    run(0.1);
    final early = rig.view.yaw;
    expect(early, greaterThan(CarView.overview.yaw));
    expect(rig.isMoving, isTrue);

    run(3);
    expect(rig.view.yaw, greaterThan(early));
    expect(rig.isMoving, isFalse);
  });

  test('terbang ke tiap bagian lewat putaran terpendek', () {
    rig.rotateBy(5 * math.pi);
    for (final part in CarPart.values) {
      final start = rig.view.yaw;
      final goal = CarView.of(part);
      rig.flyTo(goal, animated: true);
      run(1);
      expect(rig.isMoving, isFalse);
      expect(rig.view.distance, closeTo(goal.distance, 1e-9));
      expect(math.cos(rig.view.yaw), closeTo(math.cos(goal.yaw), 1e-9));
      expect((rig.view.yaw - start).abs(), lessThanOrEqualTo(math.pi + 1e-9));
    }
  });

  test('langsung pindah saat Reduce Motion', () {
    rig.flyTo(CarView.of(CarPart.hood), animated: false);
    expect(rig.isMoving, isFalse);
    expect(rig.view.distance, CarView.of(CarPart.hood).distance);
  });

  test('geseran membatalkan penerbangan', () {
    rig.flyTo(CarView.of(CarPart.power), animated: true);
    run(0.2);
    rig.rotateBy(0.1);
    expect(rig.isMoving, isFalse);
  });

  test('kamera tidak pernah berada di dalam badan mobil', () {
    for (final part in [null, ...CarPart.values]) {
      for (var turn = 0.0; turn < 2 * math.pi; turn += 0.1) {
        final eye = CarView.of(part).withYaw(turn).eye;
        final isInside = eye.x.abs() < 1.2 && eye.y < 1.2 && eye.z.abs() < 2.4;
        expect(isInside, isFalse, reason: '$part pada $turn');
      }
    }
  });
}
