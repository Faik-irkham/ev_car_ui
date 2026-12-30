import 'package:equatable/equatable.dart';

enum DocumentStatus { valid, expiringSoon, expired }

class VehicleDocument extends Equatable {
  const VehicleDocument({
    required this.name,
    required this.number,
    required this.expiresOn,
  });

  static const reminderDays = 30;

  final String name;
  final String number;

  /// Hari terakhir dokumen masih berlaku.
  final DateTime expiresOn;

  /// Selisih hari kalender. Negatif bila sudah lewat.
  int daysLeft(DateTime today) => DateTime.utc(
    expiresOn.year,
    expiresOn.month,
    expiresOn.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  DocumentStatus statusOn(DateTime today) => switch (daysLeft(today)) {
    < 0 => DocumentStatus.expired,
    <= reminderDays => DocumentStatus.expiringSoon,
    _ => DocumentStatus.valid,
  };

  @override
  List<Object?> get props => [name, number, expiresOn];
}
