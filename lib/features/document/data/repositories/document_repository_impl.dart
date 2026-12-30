import '../../../../core/error/failure.dart';
import '../../domain/entities/service_record.dart';
import '../../domain/entities/vehicle_document.dart';
import '../../domain/repositories/document_repository.dart';
import '../data_sources/document_data_source.dart';
import '../mappers/document_mapper.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  const DocumentRepositoryImpl(this._dataSource);

  final DocumentDataSource _dataSource;

  @override
  Future<List<VehicleDocument>> fetchDocuments() async {
    final documents = _parse(
      await _dataSource.fetchDocuments(),
      documentFromJson,
    );
    return documents..sort((a, b) => a.expiresOn.compareTo(b.expiresOn));
  }

  @override
  Future<List<ServiceRecord>> fetchServiceHistory() async {
    final records = _parse(
      await _dataSource.fetchServiceHistory(),
      serviceRecordFromJson,
    );
    return records..sort((a, b) => b.date.compareTo(a.date));
  }

  static List<T> _parse<T>(
    List<Map<String, dynamic>> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    try {
      return json.map(fromJson).toList();
    } on FormatException catch (error) {
      throw InvalidDataFailure(error.message);
    }
  }
}
