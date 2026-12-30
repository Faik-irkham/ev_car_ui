import '../../features/account/data/data_sources/mock_account_data_source.dart';
import '../../features/account/data/repositories/account_repository_impl.dart';
import '../../features/account/domain/repositories/account_repository.dart';
import '../../features/document/data/data_sources/mock_document_data_source.dart';
import '../../features/document/data/repositories/document_repository_impl.dart';
import '../../features/document/domain/repositories/document_repository.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/trip/data/data_sources/mock_trip_data_source.dart';
import '../../features/trip/data/repositories/trip_repository_impl.dart';
import '../../features/trip/domain/repositories/trip_repository.dart';
import '../../features/vehicle/data/data_sources/mock_vehicle_data_source.dart';
import '../../features/vehicle/data/repositories/vehicle_repository_impl.dart';
import '../../features/vehicle/domain/repositories/vehicle_repository.dart';
import '../../features/vehicle/presentation/car3d/car_model.dart';

/// Satu-satunya tempat implementasi repository dan pemuat mobil 3D dipilih.
class AppDependencies {
  const AppDependencies({
    required this.vehicleRepository,
    required this.tripRepository,
    required this.documentRepository,
    required this.accountRepository,
    required this.settingsRepository,
    required this.loadCarModel,
  });

  /// Data mobil masih contoh. Pengaturan sudah tersimpan sungguhan di ponsel.
  static Future<AppDependencies> createMock() async => AppDependencies(
    vehicleRepository: VehicleRepositoryImpl(MockVehicleDataSource()),
    tripRepository: const TripRepositoryImpl(MockTripDataSource()),
    documentRepository: const DocumentRepositoryImpl(MockDocumentDataSource()),
    accountRepository: const AccountRepositoryImpl(MockAccountDataSource()),
    settingsRepository: await SettingsRepositoryImpl.create(),
    loadCarModel: CarModel.load,
  );

  final VehicleRepository vehicleRepository;
  final TripRepository tripRepository;
  final DocumentRepository documentRepository;
  final AccountRepository accountRepository;
  final SettingsRepository settingsRepository;
  final CarModelLoader loadCarModel;
}
