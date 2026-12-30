import 'package:equatable/equatable.dart';

enum PressureUnit { bar, psi }

class AppSettings extends Equatable {
  const AppSettings({
    this.pressureUnit = PressureUnit.bar,
    this.confirmUnlock = false,
  });

  final PressureUnit pressureUnit;

  /// Minta konfirmasi sebelum membuka kunci mobil.
  final bool confirmUnlock;

  AppSettings copyWith({PressureUnit? pressureUnit, bool? confirmUnlock}) =>
      AppSettings(
        pressureUnit: pressureUnit ?? this.pressureUnit,
        confirmUnlock: confirmUnlock ?? this.confirmUnlock,
      );

  @override
  List<Object?> get props => [pressureUnit, confirmUnlock];
}
