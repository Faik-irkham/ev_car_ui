import 'package:ev_car_ui/features/vehicle/presentation/car3d/car_arrival.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('melaju dari belakang, melambat, lalu berhenti di titik parkir', () {
    final arrival = CarArrival();
    var offset = arrival.offset;
    var lastStep = double.infinity;
    expect(offset, lessThan(-10));
    while (arrival.isMoving) {
      arrival.tick(0.1);
      final step = arrival.offset - offset;
      expect(step, inInclusiveRange(0, lastStep));
      lastStep = step;
      offset = arrival.offset;
    }
    expect(arrival.offset, 0);
    expect(arrival.wheelTurn, 0);
    expect(arrival.steering, 1);
  });

  test('roda berputar sejauh jarak yang ditempuh', () {
    final arrival = CarArrival();
    expect(arrival.wheelTurn * 0.38, closeTo(arrival.offset, 1e-9));
  });

  test('roda depan lurus selama masih melaju kencang', () {
    final arrival = CarArrival()..tick(1);
    expect(arrival.steering, 0);
  });

  test('sudah parkir sejak awal', () {
    final arrival = CarArrival.parked();
    expect(arrival.isMoving, isFalse);
    expect(arrival.offset, 0);
    expect(arrival.steering, 1);
  });
}
