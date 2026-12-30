import '../entities/trip.dart';

abstract interface class TripRepository {
  /// `null` bila mobil belum pernah dipakai. Melempar `Failure` bila gagal.
  Future<Trip?> fetchLastTrip();
}
