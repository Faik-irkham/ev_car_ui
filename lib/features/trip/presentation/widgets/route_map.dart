import 'package:material_ui/material_ui.dart';

import '../../domain/entities/geo_point.dart';
import 'route_projection.dart';

/// Sketsa rute tanpa layanan peta. Jalan samar di sekitarnya hanyalah
/// perpanjangan ruas rute, bukan jaringan jalan sebenarnya.
class RouteMap extends StatelessWidget {
  const RouteMap({super.key, required this.route, required this.label});

  final List<GeoPoint> route;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      image: true,
      label: label,
      child: CustomPaint(
        size: const Size(double.infinity, 176),
        painter: _RouteMapPainter(
          route: route,
          groundColor: colors.surfaceContainerHigh,
          streetColor: colors.outline,
          roadColor: colors.surface,
          markColor: colors.onSurface,
        ),
      ),
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  const _RouteMapPainter({
    required this.route,
    required this.groundColor,
    required this.streetColor,
    required this.roadColor,
    required this.markColor,
  });

  static const _padding = 32.0;
  static const _dash = 8.0;
  static const _dashGap = 6.0;

  final List<GeoPoint> route;
  final Color groundColor;
  final Color streetColor;
  final Color roadColor;
  final Color markColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(groundColor, BlendMode.src);

    final points = projectRoute(route, size, padding: _padding);
    if (points.length < 2) return;

    final street = Paint()
      ..color = streetColor
      ..strokeWidth = 2;
    for (var i = 1; i < points.length; i++) {
      final direction = points[i] - points[i - 1];
      if (direction.distance == 0) continue;
      final reach = direction / direction.distance * size.longestSide;
      canvas.drawLine(points[i - 1] - reach, points[i] + reach, street);
    }

    final path = Path()..addPolygon(points, false);
    canvas.drawPath(
      path,
      Paint()
        ..color = roadColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final mark = Paint()
      ..color = markColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += _dash + _dashGap) {
        canvas.drawPath(metric.extractPath(d, d + _dash), mark);
      }
    }

    // Asal berupa lingkaran kosong, tujuan berupa lingkaran penuh.
    canvas
      ..drawCircle(points.first, 8, Paint()..color = markColor)
      ..drawCircle(points.first, 4, Paint()..color = roadColor)
      ..drawCircle(points.last, 8, Paint()..color = markColor);
  }

  @override
  bool shouldRepaint(_RouteMapPainter old) =>
      old.route != route ||
      old.groundColor != groundColor ||
      old.streetColor != streetColor ||
      old.roadColor != roadColor ||
      old.markColor != markColor;
}
