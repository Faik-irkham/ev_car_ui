import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';

/// Mobil generik tampak atas, menghadap ke atas layar. Ganti isi widget ini
/// saat gambar final tersedia.
class CarIllustration extends StatelessWidget {
  const CarIllustration({
    super.key,
    required this.areLightsOn,
    required this.isHoodOpen,
  });

  final bool areLightsOn;
  final bool isHoodOpen;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label: 'Ilustrasi mobil tampak atas',
      child: AspectRatio(
        aspectRatio: _CarPainter.viewBox.width / _CarPainter.viewBox.height,
        child: TweenAnimationBuilder(
          tween: Tween(end: areLightsOn ? 1.0 : 0.0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.stateChange,
          builder: (context, beam, _) => CustomPaint(
            painter: _CarPainter(beam: beam, isHoodOpen: isHoodOpen),
          ),
        ),
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  const _CarPainter({required this.beam, required this.isHoodOpen});

  /// Badan mobil menempati 100 x 212. Sisanya ruang untuk spion dan sorot
  /// lampu.
  static const viewBox = Rect.fromLTRB(-8, -44, 108, 216);

  /// Kekuatan sorot lampu, 0 sampai 1.
  final double beam;
  final bool isHoodOpen;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / viewBox.width)
      ..translate(-viewBox.left, -viewBox.top);

    _paintMirrored(canvas, _paintBeam);
    _paintMirrored(canvas, _paintWheelsAndMirror);
    _paintBody(canvas);
    _paintCabin(canvas);
    _paintMirrored(canvas, _paintSideDetails);
    _paintTailLight(canvas);
  }

  /// Menggambar sisi kiri, lalu cerminannya di sisi kanan.
  void _paintMirrored(Canvas canvas, void Function(Canvas) paintLeft) {
    paintLeft(canvas);
    canvas
      ..save()
      ..translate(100, 0)
      ..scale(-1, 1);
    paintLeft(canvas);
    canvas.restore();
  }

  void _paintBeam(Canvas canvas) {
    if (beam == 0) return;
    final path = Path()
      ..moveTo(16, 18)
      ..lineTo(-4, -44)
      ..lineTo(42, -44)
      ..lineTo(30, 10)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppColors.headlight.withValues(alpha: 0.55 * beam),
            AppColors.headlight.withValues(alpha: 0),
          ],
        ).createShader(path.getBounds()),
    );
  }

  void _paintWheelsAndMirror(Canvas canvas) {
    final tire = Paint()..color = AppColors.carTire;
    for (final top in const [34.0, 150.0]) {
      canvas.drawRRect(
        RRect.fromLTRBR(4, top, 18, top + 30, const Radius.circular(4)),
        tire,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(12, 76)
        ..lineTo(-3, 80)
        ..quadraticBezierTo(-6, 86, -1, 87)
        ..lineTo(12, 84)
        ..close(),
      Paint()..color = AppColors.carShade,
    );
  }

  void _paintBody(Canvas canvas) {
    final body = Path()
      ..moveTo(50, 4)
      ..cubicTo(68, 4, 82, 7, 87, 18)
      ..cubicTo(91, 28, 93, 40, 93, 54)
      ..cubicTo(93, 70, 90, 80, 90, 94)
      ..cubicTo(90, 120, 92, 134, 93, 150)
      ..cubicTo(94, 172, 93, 190, 87, 200)
      ..cubicTo(82, 207, 68, 210, 50, 210)
      ..cubicTo(32, 210, 18, 207, 13, 200)
      ..cubicTo(7, 190, 6, 172, 7, 150)
      ..cubicTo(8, 134, 10, 120, 10, 94)
      ..cubicTo(10, 80, 7, 70, 7, 54)
      ..cubicTo(7, 40, 9, 28, 13, 18)
      ..cubicTo(18, 7, 32, 4, 50, 4)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            AppColors.carShade,
            AppColors.carBody,
            AppColors.carBody,
            AppColors.carShade,
          ],
          stops: [0, 0.22, 0.78, 1],
        ).createShader(body.getBounds()),
    );

    final hood = Path()
      ..moveTo(31, 14)
      ..quadraticBezierTo(50, 10, 69, 14)
      ..lineTo(76, 58)
      ..quadraticBezierTo(50, 50, 24, 58)
      ..close();
    canvas.drawPath(
      hood,
      isHoodOpen
          ? (Paint()..color = AppColors.carGlass)
          : (Paint()
              ..color = AppColors.carShade
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1),
    );
  }

  void _paintCabin(Canvas canvas) {
    final glass = Path()
      ..moveTo(50, 64)
      ..cubicTo(66, 64, 79, 68, 82, 76)
      ..cubicTo(84, 100, 84, 140, 81, 166)
      ..cubicTo(78, 180, 66, 185, 50, 185)
      ..cubicTo(34, 185, 22, 180, 19, 166)
      ..cubicTo(16, 140, 16, 100, 18, 76)
      ..cubicTo(21, 68, 34, 64, 50, 64)
      ..close();
    canvas.drawPath(glass, Paint()..color = AppColors.carGlass);

    // Rangka atap memisahkan kaca depan, atap kaca, jendela, dan kaca belakang.
    final frame = Path()
      ..moveTo(18, 75)
      ..lineTo(27, 96)
      ..lineTo(27, 152)
      ..lineTo(20, 169)
      ..moveTo(82, 75)
      ..lineTo(73, 96)
      ..lineTo(73, 152)
      ..lineTo(80, 169)
      ..moveTo(27, 96)
      ..quadraticBezierTo(50, 89, 73, 96)
      ..moveTo(27, 152)
      ..quadraticBezierTo(50, 158, 73, 152);
    canvas.drawPath(
      frame,
      Paint()
        ..color = AppColors.carBody
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintSideDetails(Canvas canvas) {
    canvas
      ..drawLine(
        const Offset(18, 20),
        const Offset(27, 11.5),
        Paint()
          ..color = Color.lerp(AppColors.carGlass, AppColors.headlight, beam)!
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round,
      )
      // Pilar tengah, batas pintu depan dan belakang.
      ..drawLine(
        const Offset(10, 122),
        const Offset(27, 122),
        Paint()
          ..color = AppColors.carShade
          ..strokeWidth = 1.5,
      );
  }

  void _paintTailLight(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(19, 200)
        ..quadraticBezierTo(50, 207, 81, 200),
      Paint()
        ..color = AppColors.carTailLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CarPainter old) =>
      old.beam != beam || old.isHoodOpen != isHoodOpen;
}
