/// Kegagalan yang boleh sampai ke lapisan presentation.
sealed class Failure implements Exception {
  const Failure();
}

/// Mobil atau server tidak bisa dihubungi. Layak dicoba lagi.
final class ConnectionFailure extends Failure {
  const ConnectionFailure();

  @override
  String toString() => 'ConnectionFailure';
}

/// Respons diterima, tetapi isinya tidak sesuai format yang diharapkan.
final class InvalidDataFailure extends Failure {
  const InvalidDataFailure(this.details);

  final String details;

  @override
  String toString() => 'InvalidDataFailure: $details';
}
