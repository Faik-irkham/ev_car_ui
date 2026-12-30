/// Mengembalikan JSON mentah dan melempar `ConnectionFailure` bila server
/// tidak bisa dihubungi.
abstract interface class DocumentDataSource {
  Future<List<Map<String, dynamic>>> fetchDocuments();

  Future<List<Map<String, dynamic>>> fetchServiceHistory();
}
