import '../../../../core/error/failure.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trip_repository.dart';
import '../data_sources/trip_data_source.dart';
import '../mappers/trip_mapper.dart';

class TripRepositoryImpl implements TripRepository {
  const TripRepositoryImpl(this._dataSource);

  final TripDataSource _dataSource;

  @override
  Future<Trip?> fetchLastTrip() async {
    final json = await _dataSource.fetchLastTrip();
    if (json == null) return null;
    try {
      return tripFromJson(json);
    } on FormatException catch (error) {
      throw InvalidDataFailure(error.message);
    }
  }
}
