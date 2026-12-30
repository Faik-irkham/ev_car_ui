import '../../domain/entities/service_record.dart';
import '../../domain/entities/vehicle_document.dart';

/// Melempar [FormatException] bila ada field yang hilang atau salah tipe.
VehicleDocument documentFromJson(Map<String, dynamic> json) {
  if (json case {
    'name': final String name,
    'number': final String number,
    'expires_on': final String expiresOn,
  }) {
    return VehicleDocument(
      name: name,
      number: number,
      expiresOn: DateTime.parse(expiresOn),
    );
  }
  throw const FormatException('Data dokumen tidak lengkap');
}

/// Melempar [FormatException] bila ada field yang hilang atau salah tipe.
ServiceRecord serviceRecordFromJson(Map<String, dynamic> json) {
  if (json case {
    'date': final String date,
    'description': final String description,
    'workshop_name': final String workshopName,
    'odometer_km': final int odometerKm,
  }) {
    return ServiceRecord(
      date: DateTime.parse(date),
      description: description,
      workshopName: workshopName,
      odometerKm: odometerKm,
    );
  }
  throw const FormatException('Data servis tidak lengkap');
}
