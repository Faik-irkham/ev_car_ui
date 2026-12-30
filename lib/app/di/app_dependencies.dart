import '../../features/trip/data/data_sources/mock_trip_data_source.dart';
import '../../features/trip/data/repositories/trip_repository_impl.dart';
import '../../features/trip/domain/repositories/trip_repository.dart';
import '../../features/vehicle/data/data_sources/mock_vehicle_data_source.dart';
import '../../features/vehicle/data/repositories/vehicle_repository_impl.dart';
import '../../features/vehicle/domain/repositories/vehicle_repository.dart';

/// Satu-satunya tempat implementasi repository dipilih.
class AppDependencies {
  const AppDependencies({
    required this.vehicleRepository,
    required this.tripRepository,
  });

  factory AppDependencies.mock() => AppDependencies(
    vehicleRepository: VehicleRepositoryImpl(MockVehicleDataSource()),
    tripRepository: const TripRepositoryImpl(MockTripDataSource()),
  );

  final VehicleRepository vehicleRepository;
  final TripRepository tripRepository;
}
