import '../../domain/entities/vehicle.dart';

extension LightModeLabel on LightMode {
  String get label => switch (this) {
    LightMode.off => 'Mati',
    LightMode.auto => 'Otomatis',
    LightMode.on => 'Menyala',
  };
}
