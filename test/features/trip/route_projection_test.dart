import 'dart:ui';

import 'package:ev_car_ui/features/trip/domain/entities/geo_point.dart';
import 'package:ev_car_ui/features/trip/presentation/widgets/route_projection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const size = Size(300, 100);

  test('rute muat di dalam area dengan utara di atas', () {
    final points = projectRoute(
      const [GeoPoint(-6.3, 106.7), GeoPoint(-6.2, 106.9)],
      size,
      padding: 10,
    );

    final area = (Offset.zero & size).deflate(9.99);
    expect(points.every(area.contains), isTrue);
    expect(points.last.dy, lessThan(points.first.dy));
    expect(points.last.dx, greaterThan(points.first.dx));
  });

  test('rute kosong dan titik yang sama tidak menghasilkan nilai rusak', () {
    expect(projectRoute(const [], size, padding: 10), isEmpty);
    expect(
      projectRoute(
        const [GeoPoint(-6.2, 106.8), GeoPoint(-6.2, 106.8)],
        size,
        padding: 10,
      ),
      everyElement(const Offset(150, 50)),
    );
  });
}
