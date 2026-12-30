import 'dart:async';

import 'package:ev_car_ui/app/di/app_dependencies.dart';
import 'package:ev_car_ui/core/error/failure.dart';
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

AppDependencies fakeDependencies({
  FakeVehicleDataSource? vehicle,
  FakeTripDataSource? trip,
}) => AppDependencies(
  vehicleRepository: VehicleRepositoryImpl(vehicle ?? FakeVehicleDataSource()),
  tripRepository: TripRepositoryImpl(trip ?? FakeTripDataSource()),
);
