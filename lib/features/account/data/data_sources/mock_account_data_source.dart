import 'account_data_source.dart';

/// Data contoh selama API belum tersedia. Bukan pengguna sungguhan.
class MockAccountDataSource implements AccountDataSource {
  const MockAccountDataSource({
    this.latency = const Duration(milliseconds: 600),
  });

  final Duration latency;

  @override
  Future<Map<String, dynamic>> fetchProfile() async {
    await Future<void>.delayed(latency);
    return const {'name': 'Pengguna Contoh', 'email': 'pengguna@example.com'};
  }
}
