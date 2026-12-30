import 'dart:math';
import 'dart:ui';

import '../../domain/entities/geo_point.dart';

/// Memetakan rute ke dalam [size] dengan utara di atas dan proporsi terjaga.
List<Offset> projectRoute(
  List<GeoPoint> route,
  Size size, {
  required double padding,
}) {
  if (route.isEmpty) return const [];

  final meanLatitude =
      route.map((p) => p.latitude).reduce((a, b) => a + b) / route.length;
  final longitudeScale = cos(meanLatitude * pi / 180);
  final points = [
    for (final p in route) Offset(p.longitude * longitudeScale, -p.latitude),
  ];

  var bounds = Rect.fromPoints(points.first, points.first);
  for (final point in points) {
    bounds = bounds.expandToInclude(Rect.fromPoints(point, point));
  }

  final available = Size(
    max(0, size.width - 2 * padding),
    max(0, size.height - 2 * padding),
  );
  final scales = [
    if (bounds.width > 0) available.width / bounds.width,
    if (bounds.height > 0) available.height / bounds.height,
  ];
  final scale = scales.isEmpty ? 0.0 : scales.reduce(min);
  final center = size.center(Offset.zero);
  return [for (final p in points) center + (p - bounds.center) * scale];
}
