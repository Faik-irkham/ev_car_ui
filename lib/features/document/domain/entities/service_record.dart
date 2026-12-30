import 'package:equatable/equatable.dart';

class ServiceRecord extends Equatable {
  const ServiceRecord({
    required this.date,
    required this.description,
    required this.workshopName,
    required this.odometerKm,
  });

  final DateTime date;
  final String description;
  final String workshopName;
  final int odometerKm;

  @override
  List<Object?> get props => [date, description, workshopName, odometerKm];
}
