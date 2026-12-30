import '../../../../core/load/load_cubit.dart';
import '../../domain/entities/vehicle_document.dart';
import '../../domain/repositories/document_repository.dart';

class DocumentsCubit extends LoadCubit<List<VehicleDocument>> {
  DocumentsCubit(DocumentRepository repository)
    : super(repository.fetchDocuments);
}
