import 'document_data_source.dart';

/// Data contoh selama API belum tersedia. Tanggalnya dihitung dari hari ini
/// agar contohnya tidak kedaluwarsa.
class MockDocumentDataSource implements DocumentDataSource {
  const MockDocumentDataSource({
    this.latency = const Duration(milliseconds: 600),
  });

  final Duration latency;

  @override
  Future<List<Map<String, dynamic>>> fetchDocuments() async {
    await Future<void>.delayed(latency);
    return [
      {
        'name': 'STNK',
        'number': 'CONTOH-STNK-01',
        'expires_on': _daysFromToday(1210),
      },
      {
        'name': 'Asuransi',
        'number': 'CONTOH-POLIS-01',
        'expires_on': _daysFromToday(204),
      },
      {
        'name': 'Pajak tahunan',
        'number': 'CONTOH-PAJAK-01',
        'expires_on': _daysFromToday(12),
      },
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> fetchServiceHistory() async {
    await Future<void>.delayed(latency);
    return [
      {
        'date': _daysFromToday(-48),
        'description': 'Rotasi ban dan pemeriksaan rem',
        'workshop_name': 'Bengkel Contoh',
        'odometer_km': 18240,
      },
      {
        'date': _daysFromToday(-231),
        'description': 'Ganti filter kabin',
        'workshop_name': 'Bengkel Contoh',
        'odometer_km': 10105,
      },
      {
        'date': _daysFromToday(-402),
        'description': 'Pemeriksaan pertama',
        'workshop_name': 'Bengkel Contoh',
        'odometer_km': 1020,
      },
    ];
  }

  static String _daysFromToday(int days) {
    final today = DateTime.now();
    return DateTime(
      today.year,
      today.month,
      today.day + days,
    ).toIso8601String();
  }
}
