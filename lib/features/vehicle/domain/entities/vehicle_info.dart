import 'package:equatable/equatable.dart';

class VehicleInfo extends Equatable {
  const VehicleInfo({
    required this.name,
    required this.plateNumber,
    required this.vin,
    required this.modelYear,
    required this.colorName,
  });

  final String name;
  final String plateNumber;
  final String vin;
  final int modelYear;
  final String colorName;

  @override
  List<Object?> get props => [name, plateNumber, vin, modelYear, colorName];
}
