import 'dart:math' as math;

import 'package:flutter_scene/scene.dart' hide Material;
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' show Vector2, Vector3;

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/vehicle.dart';
import 'car_arrival.dart';
import 'car_camera_rig.dart';
import 'car_hotspot.dart';
import 'car_model.dart';
import 'car_part.dart';
import 'car_pose.dart';
import 'car_view.dart';
import 'road_set.dart';

/// Panggung mobil 3D di jalan malam, tembus pandang di belakang mobilnya.
/// Geser mendatar untuk memutar, ketuk untuk memilih bagian. Geseran tegak
/// tetap menggulir halaman.
class CarStage extends StatefulWidget {
  const CarStage({
    super.key,
    required this.model,
    required this.vehicle,
    required this.onTap,
    required this.centerY,
    this.tapHint,
    this.focus,
    this.arrives = false,
    this.showsHotspots = false,
  });

  final CarModel model;
  final Vehicle vehicle;

  /// Letak tengah mobil pada tinggi panggung, 0 di atas sampai 1 di bawah.
  final double centerY;

  /// Bagian yang sedang didekati, atau null untuk seluruh mobil.
  final CarPart? focus;

  /// Mobil melaju masuk saat pertama tampil. Tanpa ini mobilnya berputar.
  final bool arrives;

  final bool showsHotspots;

  /// Dipanggil dengan bagian yang diketuk, atau null kalau di luar mobil.
  final ValueChanged<CarPart?> onTap;

  /// Akibat ketukan bagi pembaca layar, atau null kalau ketukannya tidak
  /// mengubah apa pun.
  final String? tapHint;

  @override
  State<CarStage> createState() => _CarStageState();
}

class _CarStageState extends State<CarStage> {
  /// Setengah lebar pandangan pada jarak satu meter.
  static const _halfWidth = 0.43;

  /// Setengah tinggi pandangan paling sedikit, supaya mobil tidak terpotong
  /// atas bawah di panggung yang pendek.
  static const _minHalfHeight = 0.467;
  static const _radiansPerPixel = 0.011;
  static const _stepRadians = math.pi / 4;
  static const _hotspotReach = 26.0;

  /// Putaran masuk, sebagai isyarat bahwa mobilnya bisa diputar.
  static const _entranceRadians = 1.4;

  final _view = SceneViewController();
  final _scene = Scene();
  final _frame = _FrameSignal();
  late final CarCameraRig _rig;
  late final CarArrival _arrival;
  late final CarPose _pose = CarPose(widget.vehicle);
  Size _size = Size.zero;
  bool _isPrepared = false;

  bool get _animates => !MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _scene
      ..add(widget.model.root)
      ..add(RoadSet().node)
      ..add(
        Node(name: 'Cahaya belakang')
          ..position = Vector3(-3.5, 4.5, -5)
          ..addComponent(
            SpotLightComponent(
              SpotLight(
                color: Vector3(0.72, 0.9, 1),
                intensity: 45,
                radius: 1,
                range: 18,
                direction: Vector3(3.5, -4, 5),
                innerConeAngle: 0.3,
                outerConeAngle: 0.7,
              ),
            ),
          ),
      )
      ..directionalLight = DirectionalLight(
        direction: Vector3(-0.35, -1, -0.45),
        intensity: 1.5,
        castsShadow: true,
        shadowMaxDistance: 24,
        shadowCascadeCount: 1,
        shadowSoftness: 0.25,
      )
      ..environmentSettings = EnvironmentSettings(
        environmentIntensity: 0.55,
        ambientOcclusionEnabled: true,
        ambientOcclusionIntensity: 0.8,
        bloomEnabled: true,
        bloomThreshold: 1.6,
        bloomIntensity: 0.12,
        bloomScatter: 0.5,
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isPrepared) return;
    _isPrepared = true;
    final view = CarView.of(widget.focus);
    final arrives = widget.arrives && _animates;
    _arrival = arrives ? CarArrival() : CarArrival.parked();
    _rig = CarCameraRig(
      !_animates
          ? view
          : arrives
          ? CarView.roadside
          : view.withYaw(view.yaw + _entranceRadians),
    );
    if (_animates) {
      _rig.flyTo(
        view,
        animated: true,
        seconds: arrives ? CarArrival.seconds : 1.2,
      );
    }
  }

  @override
  void didUpdateWidget(CarStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focus != oldWidget.focus) {
      _rig.flyTo(CarView.of(widget.focus), animated: _animates);
    }
    if (widget.vehicle != oldWidget.vehicle) {
      // Di tab yang tersembunyi, animasinya baru akan terputar saat tab itu
      // dibuka lagi, lama setelah kejadiannya.
      final isVisible = TickerMode.valuesOf(context).enabled;
      _pose.follow(widget.vehicle, animated: _animates && isVisible);
    }
    _view.requestFrame();
  }

  @override
  void dispose() {
    _scene
      ..removeAll()
      ..dispose();
    _frame.dispose();
    super.dispose();
  }

  void _onTick(Duration _, double delta) {
    // Setelah lama diam, selisih waktunya besar dan gerakannya akan melompat.
    final seconds = math.min(delta, 1 / 30);
    final wasMoving = _rig.isMoving;
    _rig.tick(seconds);
    _pose.tick(seconds);
    _arrival.tick(seconds);
    // Materialnya dipakai bersama panggung di tab lain, jadi hanya panggung
    // yang sedang tampil yang boleh mengubahnya, yaitu di sini.
    widget.model.apply(_pose, _arrival);
    if (_rig.isMoving || _pose.isMoving || _arrival.isMoving) {
      _view.requestFrame(settleFrames: 2);
    }
    if (wasMoving && !_rig.isMoving) setState(() {});
    _frame.notify();
  }

  PerspectiveCamera _camera() {
    final view = _rig.view;
    final aspect = _size.isEmpty ? 1.0 : _size.aspectRatio;
    final halfHeight = math.max(_halfWidth / aspect, _minHalfHeight);
    // Menggeser kamera dan sasarannya bersamaan memindahkan mobil di layar
    // tanpa mengubah sudut pandangnya.
    final lift = Vector3(
      0,
      (2 * widget.centerY - 1) * halfHeight * view.distance,
      0,
    );
    return PerspectiveCamera(
      fovRadiansY: 2 * math.atan(halfHeight),
      position: view.eye + lift,
      target: view.target + lift,
      fovNear: 0.3,
      fovFar: 80,
    );
  }

  Offset? _screenPointOf(CarHotspot hotspot, PerspectiveCamera camera) {
    final point = hotspot.visiblePoint(camera.position, hood: _pose.hood);
    if (point == null) return null;
    final screen = camera.worldToScreen(
      point,
      Size2D(_size.width, _size.height),
    );
    return screen == null ? null : Offset(screen.x, screen.y);
  }

  void _rotate(double radians) {
    _rig.rotateBy(radians);
    _view.requestFrame();
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_animates) return setState(() {});
    _rig.fling(-details.velocity.pixelsPerSecond.dx * _radiansPerPixel);
    _view.requestFrame();
  }

  void _onTapUp(TapUpDetails details) {
    final position = details.localPosition;
    final camera = _camera();
    if (widget.showsHotspots) {
      for (final hotspot in CarHotspot.all) {
        final point = _screenPointOf(hotspot, camera);
        if (point != null && (point - position).distance < _hotspotReach) {
          return widget.onTap(hotspot.part);
        }
      }
    }
    final hit = _scene.raycast(
      camera.screenPointToRay(
        Vector2(position.dx, position.dy),
        Size2D(_size.width, _size.height),
      ),
    );
    widget.onTap(hit == null ? null : CarModel.partOf(hit.node));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label: 'Mobil 3D ${widget.vehicle.info.name}',
      value: _describeSide(_rig.view.yaw),
      increasedValue: _describeSide(_rig.view.yaw + _stepRadians),
      decreasedValue: _describeSide(_rig.view.yaw - _stepRadians),
      onIncrease: () => setState(() => _rotate(_stepRadians)),
      onDecrease: () => setState(() => _rotate(-_stepRadians)),
      onTapHint: widget.tapHint,
      onTap: widget.tapHint == null ? null : () => widget.onTap(null),
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTapUp: _onTapUp,
        onHorizontalDragUpdate: (details) =>
            _rotate(-details.delta.dx * _radiansPerPixel),
        onHorizontalDragEnd: _onDragEnd,
        child: LayoutBuilder(
          builder: (context, constraints) {
            _size = constraints.biggest;
            return CustomPaint(
              size: _size,
              foregroundPainter: widget.showsHotspots
                  ? _HotspotPainter(this, widget.focus)
                  : null,
              child: SceneView(
                _scene,
                controller: _view,
                cameraBuilder: (_) => _camera(),
                onTick: _onTick,
                renderMode: SceneRenderMode.onDemand,
                settleFrames: 3,
                warmUp: true,
                loadingBuilder: (_, _) => const SizedBox.expand(),
              ),
            );
          },
        ),
      ),
    );
  }

  static String _describeSide(double yaw) {
    const sides = [
      'dari depan',
      'dari depan kiri',
      'dari kiri',
      'dari belakang kiri',
      'dari belakang',
      'dari belakang kanan',
      'dari kanan',
      'dari depan kanan',
    ];
    return sides[(yaw / _stepRadians).round() % sides.length];
  }
}

class _FrameSignal extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// Titik pada bagian yang bisa diketuk, mengikuti putaran mobil. Yang terpilih
/// berwarna aksen.
class _HotspotPainter extends CustomPainter {
  _HotspotPainter(this._stage, this._selected) : super(repaint: _stage._frame);

  final _CarStageState _stage;
  final CarPart? _selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (_stage._arrival.isMoving) return;
    final camera = _stage._camera();
    for (final hotspot in CarHotspot.all) {
      final point = _stage._screenPointOf(hotspot, camera);
      if (point == null) continue;
      final color = hotspot.part == _selected
          ? AppColors.accent
          : AppColors.textPrimary;
      canvas
        ..drawCircle(
          point,
          11,
          Paint()..color = AppColors.background.withValues(alpha: 0.55),
        )
        ..drawCircle(
          point,
          11,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        )
        ..drawCircle(point, 4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_HotspotPainter old) => old._selected != _selected;
}
