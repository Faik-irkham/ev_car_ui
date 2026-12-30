import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';

/// Persentase sebagai deretan marka jalan. Hanya visual: angkanya harus
/// tertulis di dekatnya.
class LaneGauge extends StatelessWidget {
  const LaneGauge({
    super.key,
    required this.percent,
    required this.segments,
    required this.height,
    required this.color,
  });

  final int percent;
  final int segments;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: TweenAnimationBuilder(
        tween: Tween(end: percent / 100),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.stateChange,
        builder: (context, fraction, _) => CustomPaint(
          size: Size(double.infinity, height),
          painter: _LaneGaugePainter(
            fraction: fraction,
            segments: segments,
            color: color,
            trackColor: Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
    );
  }
}

class _LaneGaugePainter extends CustomPainter {
  const _LaneGaugePainter({
    required this.fraction,
    required this.segments,
    required this.color,
    required this.trackColor,
  });

  static const _gap = 4.0;

  final double fraction;
  final int segments;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final segmentWidth = (size.width - _gap * (segments - 1)) / segments;
    final marks = Path();
    for (var i = 0; i < segments; i++) {
      marks.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            i * (segmentWidth + _gap),
            0,
            segmentWidth,
            size.height,
          ),
          const Radius.circular(2),
        ),
      );
    }
    canvas
      ..drawPath(marks, Paint()..color = trackColor)
      ..clipRect(Rect.fromLTWH(0, 0, size.width * fraction, size.height))
      ..drawPath(marks, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LaneGaugePainter old) =>
      old.fraction != fraction ||
      old.segments != segments ||
      old.color != color ||
      old.trackColor != trackColor;
}
