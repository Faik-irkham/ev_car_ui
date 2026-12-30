import 'dart:async';

import 'package:ev_car_ui/app/di/app_dependencies.dart';
import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/account/data/data_sources/account_data_source.dart';
import 'package:ev_car_ui/features/account/data/data_sources/mock_account_data_source.dart';
import 'package:ev_car_ui/features/account/data/repositories/account_repository_impl.dart';
import 'package:ev_car_ui/features/document/data/data_sources/document_data_source.dart';
import 'package:ev_car_ui/features/document/data/data_sources/mock_document_data_source.dart';
import 'package:ev_car_ui/features/document/data/repositories/document_repository_impl.dart';
import 'package:ev_car_ui/features/settings/domain/entities/app_settings.dart';
import 'package:ev_car_ui/features/settings/domain/repositories/settings_repository.dart';
import 'package:ev_car_ui/features/trip/data/data_sources/mock_trip_data_source.dart';
import 'package:ev_car_ui/features/trip/data/data_sources/trip_data_source.dart';
import 'package:ev_car_ui/features/trip/data/repositories/trip_repository_impl.dart';
import 'package:ev_car_ui/features/vehicle/data/data_sources/mock_vehicle_data_source.dart';
import 'package:ev_car_ui/features/vehicle/data/data_sources/vehicle_data_source.dart';
import 'package:ev_car_ui/features/vehicle/data/repositories/vehicle_repository_impl.dart';

/// Data mock tanpa jeda, yang bisa dibuat gagal atau ditahan.
class FakeVehicleDataSource implements VehicleDataSource {
  final _mock = MockVehicleDataSource(latency: Duration.zero);

  Failure? failure;
  Completer<void>? gate;
  int fetchCount = 0;
  int updateCount = 0;

  /// Menimpa field data mock, misalnya `{'is_hood_open': true}`.
  Map<String, dynamic> overrides = const {};

  @override
  Future<Map<String, dynamic>> fetchVehicle() {
    fetchCount++;
    return _respond(_mock.fetchVehicle);
  }

  @override
  Future<Map<String, dynamic>> updateVehicle(Map<String, dynamic> changes) {
    updateCount++;
    return _respond(() => _mock.updateVehicle(changes));
  }

  Future<Map<String, dynamic>> _respond(
    Future<Map<String, dynamic>> Function() request,
  ) async {
    await gate?.future;
    if (failure case final failure?) throw failure;
    return {...await request(), ...overrides};
  }
}

class FakeTripDataSource implements TripDataSource {
  Failure? failure;
  bool isEmpty = false;
  int fetchCount = 0;

  @override
  Future<Map<String, dynamic>?> fetchLastTrip() async {
    fetchCount++;
    if (failure case final failure?) throw failure;
    if (isEmpty) return null;
    return const MockTripDataSource(latency: Duration.zero).fetchLastTrip();
  }
}

class FakeDocumentDataSource implements DocumentDataSource {
  static const _mock = MockDocumentDataSource(latency: Duration.zero);

  Failure? failure;
  bool isEmpty = false;

  @override
  Future<List<Map<String, dynamic>>> fetchDocuments() =>
      _respond(_mock.fetchDocuments);

  @override
  Future<List<Map<String, dynamic>>> fetchServiceHistory() =>
      _respond(_mock.fetchServiceHistory);

  Future<List<Map<String, dynamic>>> _respond(
    Future<List<Map<String, dynamic>>> Function() request,
  ) async {
    if (failure case final failure?) throw failure;
    return isEmpty ? [] : request();
  }
}

class FakeAccountDataSource implements AccountDataSource {
  Failure? failure;

  @override
  Future<Map<String, dynamic>> fetchProfile() async {
    if (failure case final failure?) throw failure;
    return const MockAccountDataSource(latency: Duration.zero).fetchProfile();
  }
}

class FakeSettingsRepository implements SettingsRepository {
  AppSettings saved = const AppSettings();

  @override
  AppSettings read() => saved;

  @override
  Future<void> save(AppSettings settings) async => saved = settings;
}

AppDependencies fakeDependencies({
  FakeVehicleDataSource? vehicle,
  FakeTripDataSource? trip,
  FakeDocumentDataSource? document,
  FakeAccountDataSource? account,
  FakeSettingsRepository? settings,
}) => AppDependencies(
  vehicleRepository: VehicleRepositoryImpl(vehicle ?? FakeVehicleDataSource()),
  tripRepository: TripRepositoryImpl(trip ?? FakeTripDataSource()),
  documentRepository: DocumentRepositoryImpl(
    document ?? FakeDocumentDataSource(),
  ),
  accountRepository: AccountRepositoryImpl(account ?? FakeAccountDataSource()),
  settingsRepository: settings ?? FakeSettingsRepository(),
  // Test berjalan tanpa GPU.
  loadCarModel: () async => null,
);
