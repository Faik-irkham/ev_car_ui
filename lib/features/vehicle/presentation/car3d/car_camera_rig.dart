import 'dart:math' as math;

import 'car_view.dart';

/// Gerak kamera: mengikuti jari, meluncur setelah dilepas, dan terbang ke
/// sudut pandang lain. Tidak bergantung pada GPU supaya bisa diuji sendiri.
class CarCameraRig {
  CarCameraRig(this._view);

  static const _partFlightSeconds = 0.7;
  static const _friction = 4.5;
  static const _maxSpin = 9.0;
  static const _restSpin = 0.03;

  CarView _view;
  double _spin = 0;
  CarView? _from;
  CarView? _to;
  double _flightTime = 0;
  double _flightSeconds = _partFlightSeconds;

  CarView get view => _view;

  bool get isMoving => _to != null || _spin != 0;

  void rotateBy(double radians) {
    stop();
    _view = _view.withYaw(_view.yaw + radians);
  }

  /// Meluncur dengan kecepatan awal [radiansPerSecond] lalu melambat.
  void fling(double radiansPerSecond) {
    _spin = radiansPerSecond.clamp(-_maxSpin, _maxSpin);
  }

  void stop() {
    _spin = 0;
    _to = null;
  }

  /// Terbang ke [destination] lewat putaran terpendek, atau langsung pindah
  /// kalau tidak [animated].
  void flyTo(
    CarView destination, {
    required bool animated,
    double seconds = _partFlightSeconds,
  }) {
    _spin = 0;
    const turn = 2 * math.pi;
    final difference = destination.yaw - _view.yaw;
    final shortest = difference - turn * (difference / turn).roundToDouble();
    final target = destination.withYaw(_view.yaw + shortest);
    if (!animated) {
      _to = null;
      _view = target;
      return;
    }
    _from = _view;
    _to = target;
    _flightTime = 0;
    _flightSeconds = seconds;
  }

  void tick(double seconds) {
    if (_to case final to?) {
      _flightTime += seconds;
      final t = (_flightTime / _flightSeconds).clamp(0.0, 1.0);
      _view = CarView.lerp(_from!, to, _easeInOut(t));
      if (t == 1) _to = null;
      return;
    }
    if (_spin == 0) return;
    _view = _view.withYaw(_view.yaw + _spin * seconds);
    _spin *= math.exp(-_friction * seconds);
    if (_spin.abs() < _restSpin) _spin = 0;
  }

  static double _easeInOut(double t) =>
      t < 0.5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;
}
