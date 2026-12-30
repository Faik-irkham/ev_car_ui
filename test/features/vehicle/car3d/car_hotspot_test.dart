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

  test('titik lampu dan kap ikut terangkat bersama kap', () {
    final eye = CarView.overview.eye;
    for (final part in [CarPart.lights, CarPart.hood]) {
      final closed = spot(part).visiblePoint(eye, hood: 0)!;
      final open = spot(part).visiblePoint(eye, hood: 1)!;
      expect(open.y, greaterThan(closed.y), reason: '$part');
    }
    final tire = spot(CarPart.tires);
    expect(tire.visiblePoint(eye, hood: 1), tire.visiblePoint(eye, hood: 0));
  });
}
