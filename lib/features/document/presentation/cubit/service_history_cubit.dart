import '../../../../core/load/load_cubit.dart';
import '../../domain/entities/service_record.dart';
import '../../domain/repositories/document_repository.dart';

class ServiceHistoryCubit extends LoadCubit<List<ServiceRecord>> {
  ServiceHistoryCubit(DocumentRepository repository)
    : super(repository.fetchServiceHistory);
}
