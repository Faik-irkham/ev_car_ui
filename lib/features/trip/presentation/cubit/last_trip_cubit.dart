import '../../../../core/load/load_cubit.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trip_repository.dart';

/// Datanya `null` bila mobil belum pernah dipakai.
class LastTripCubit extends LoadCubit<Trip?> {
  LastTripCubit(TripRepository repository) : super(repository.fetchLastTrip);
}
