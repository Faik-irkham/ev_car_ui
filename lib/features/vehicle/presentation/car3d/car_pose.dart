import 'dart:math' as math;

import '../../domain/entities/vehicle.dart';

/// Apa yang terlihat pada mobil 3D, bergerak halus menuju status [Vehicle].
class CarPose {
  CarPose(Vehicle vehicle)
    : _vehicle = vehicle,
      hood = vehicle.isHoodOpen ? 1 : 0,
      lights = _lightsOf(vehicle);

  static const _hoodSeconds = 0.8;
  static const _lightSeconds = 0.25;
  static const _blinkSeconds = 0.4;

  Vehicle _vehicle;
  double _blinkTime = 0;
  double _blinkEnd = 0;

  /// Bukaan kap depan, 0 tertutup sampai 1 terbuka.
  double hood;

  /// Terang lampu depan, 0 mati sampai 1 menyala.
  double lights;

  /// Lampu sein sedang berkedip menyala.
  bool get isSignalOn => isBlinking && (_blinkTime / _blinkSeconds) % 1 < 0.5;

  bool get isBlinking => _blinkTime < _blinkEnd;

  bool get isMoving =>
      isBlinking ||
      hood != (_vehicle.isHoodOpen ? 1 : 0) ||
      lights != _lightsOf(_vehicle);

  /// Seperti mobil sungguhan, sein berkedip sekali saat dikunci dan dua kali
  /// saat kuncinya dibuka.
  void follow(Vehicle vehicle, {required bool animated}) {
    final lockChanged = vehicle.isLocked != _vehicle.isLocked;
    _vehicle = vehicle;
    if (!animated) {
      hood = vehicle.isHoodOpen ? 1 : 0;
      lights = _lightsOf(vehicle);
      return;
    }
    if (lockChanged) {
      _blinkTime = 0;
      _blinkEnd = _blinkSeconds * (vehicle.isLocked ? 1 : 2);
    }
  }

  void tick(double seconds) {
    if (isBlinking) _blinkTime += seconds;
    hood = _approach(hood, _vehicle.isHoodOpen ? 1 : 0, seconds / _hoodSeconds);
    lights = _approach(lights, _lightsOf(_vehicle), seconds / _lightSeconds);
  }

  static double _lightsOf(Vehicle vehicle) =>
      vehicle.lightMode == LightMode.on ? 1 : 0;

  static double _approach(double value, double target, double step) =>
      value < target
      ? math.min(value + step, target)
      : math.max(value - step, target);
}
