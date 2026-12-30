import 'package:ev_car_ui/features/vehicle/data/repositories/vehicle_repository_impl.dart';
import 'package:ev_car_ui/features/vehicle/domain/entities/vehicle.dart';
import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_pose.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';

void main() {
  Future<Vehicle> vehicle(Map<String, dynamic> overrides) async {
    final source = FakeVehicleDataSource()..overrides = overrides;
    final repository = VehicleRepositoryImpl(source);
    final first = repository.watchVehicle().first;
    await repository.refresh();
    return first;
  }

  int blinksOf(CarPose pose) {
    var blinks = 0;
    var wasOn = false;
    for (var i = 0; i < 120; i++) {
      if (pose.isSignalOn && !wasOn) blinks++;
      wasOn = pose.isSignalOn;
      pose.tick(1 / 60);
    }
    return blinks;
  }

  test('status awal tampil tanpa animasi', () async {
    final pose = CarPose(
      await vehicle({'is_hood_open': true, 'light_mode': 'on'}),
    );
    expect((pose.hood, pose.lights, pose.isMoving), (1, 1, false));
  });

  test('kap dan lampu bergerak menuju status baru', () async {
    final pose = CarPose(await vehicle({}));
    expect((pose.hood, pose.lights), (0, 0));

    pose.follow(
      await vehicle({'is_hood_open': true, 'light_mode': 'on'}),
      animated: true,
    );
    pose.tick(0.1);
    expect(pose.hood, inExclusiveRange(0, 1));
    expect(pose.lights, inExclusiveRange(0, 1));
    pose.tick(1);
    expect((pose.hood, pose.lights, pose.isMoving), (1, 1, false));
  });

  test('sein berkedip dua kali saat dibuka, sekali saat dikunci', () async {
    final locked = await vehicle({'is_locked': true});
    final unlocked = await vehicle({'is_locked': false});
    final pose = CarPose(locked);
    expect(blinksOf(pose), 0);

    pose.follow(unlocked, animated: true);
    expect(blinksOf(pose), 2);
    pose.follow(locked, animated: true);
    expect(blinksOf(pose), 1);
  });

  test('Reduce Motion melompati animasi dan kedipan', () async {
    final pose = CarPose(await vehicle({'is_locked': true}));
    pose.follow(
      await vehicle({'is_locked': false, 'is_hood_open': true}),
      animated: false,
    );
    expect((pose.hood, pose.isMoving, blinksOf(pose)), (1, false, 0));
  });
}
