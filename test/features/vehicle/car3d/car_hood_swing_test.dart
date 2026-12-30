import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_hood_swing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart';

void main() {
  final nose = Vector3(0, 0, 0.26);
  final hinge = Vector3(0, CarHoodSwing.hingeY, CarHoodSwing.hingeZ);

  test('tertutup berarti tidak bergeser', () {
    expect(CarHoodSwing(0).place(nose).distanceTo(nose), closeTo(0, 1e-6));
  });

  test('hidung terangkat dan engsel di kaca depan diam', () {
    var height = nose.z;
    for (final openness in [0.25, 0.5, 0.75, 1.0]) {
      final swing = CarHoodSwing(openness);
      expect(swing.place(hinge).distanceTo(hinge), closeTo(0, 1e-6));
      expect(swing.place(nose).z, greaterThan(height));
      height = swing.place(nose).z;
    }
    expect(height, greaterThan(nose.z + 0.5));
  });

  test('titik dalam sumbu mobil terangkat, dan diam saat tertutup', () {
    final hood = Vector3(0, 0.84, 1.75);
    expect(CarHoodSwing(0).placeOnCar(hood).distanceTo(hood), closeTo(0, 1e-6));
    final opened = CarHoodSwing(1).placeOnCar(hood);
    expect(opened.y, greaterThan(hood.y + 0.2));
    expect(opened.z, lessThan(hood.z + 0.2));
  });
}
