import '../entities/service_record.dart';
import '../entities/vehicle_document.dart';

/// Semua metode melempar `Failure` bila gagal.
abstract interface class DocumentRepository {
  /// Urut dari yang paling cepat habis masa berlakunya.
  Future<List<VehicleDocument>> fetchDocuments();

  /// Urut dari servis terbaru.
  Future<List<ServiceRecord>> fetchServiceHistory();
}
