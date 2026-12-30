import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_hotspot.dart';
import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_part.dart';
import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CarHotspot spot(CarPart part) =>
      CarHotspot.all.singleWhere((hotspot) => hotspot.part == part);

  test('tiap bagian punya titik yang terlihat dari kameranya sendiri', () {
    for (final part in CarPart.values) {
      final eye = CarView.of(part).eye;
      expect(spot(part).visiblePoint(eye, hood: 0), isNotNull, reason: '$part');
    }
  });

  test('pindah ke sisi yang menghadap kamera', () {
    final eye = CarView.of(CarPart.doors).eye;
    final left = spot(CarPart.doors).visiblePoint(eye, hood: 0)!;
    final right = spot(CarPart.doors).visiblePoint(eye..x = -eye.x, hood: 0)!;
    expect(left.x, greaterThan(0));
    expect(right.x, -left.x);
  });

  test('sembunyi saat bagiannya membelakangi kamera', () {
    final behind = CarView.of(CarPart.power).eye;
    expect(spot(CarPart.lights).visiblePoint(behind, hood: 0), isNull);
    expect(spot(CarPart.power).visiblePoint(behind, hood: 0), isNotNull);
  });

  test('hanya titik kap yang ikut terangkat bersama kap', () {
    final eye = CarView.overview.eye;
    for (final part in [CarPart.hood, CarPart.lights, CarPart.tires]) {
      final closed = spot(part).visiblePoint(eye, hood: 0)!;
      final open = spot(part).visiblePoint(eye, hood: 1)!;
      expect(
        open.y,
        part == CarPart.hood ? greaterThan(closed.y + 0.2) : closed.y,
        reason: '$part',
      );
    }
  });
}
