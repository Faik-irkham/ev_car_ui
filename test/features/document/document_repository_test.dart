import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/document/data/data_sources/document_data_source.dart';
import 'package:ev_car_ui/features/document/data/data_sources/mock_document_data_source.dart';
import 'package:ev_car_ui/features/document/data/repositories/document_repository_impl.dart';
import 'package:ev_car_ui/features/document/domain/entities/vehicle_document.dart';
import 'package:flutter_test/flutter_test.dart';

class _BrokenDataSource implements DocumentDataSource {
  @override
  Future<List<Map<String, dynamic>>> fetchDocuments() async => [
    {'name': 'STNK', 'number': '1', 'expires_on': 'besok'},
  ];

  @override
  Future<List<Map<String, dynamic>>> fetchServiceHistory() async => [{}];
}

void main() {
  const repository = DocumentRepositoryImpl(
    MockDocumentDataSource(latency: Duration.zero),
  );

  test('dokumen urut dari yang paling cepat habis', () async {
    final documents = await repository.fetchDocuments();
    expect(documents.map((d) => d.name), ['Pajak tahunan', 'Asuransi', 'STNK']);
    expect(documents.first.daysLeft(DateTime.now()), 12);
  });

  test('servis urut dari yang terbaru', () async {
    final records = await repository.fetchServiceHistory();
    expect(records.map((r) => r.odometerKm), [18240, 10105, 1020]);
  });

  test('data rusak menjadi InvalidDataFailure', () async {
    final broken = DocumentRepositoryImpl(_BrokenDataSource());
    await expectLater(
      broken.fetchDocuments(),
      throwsA(isA<InvalidDataFailure>()),
    );
    await expectLater(
      broken.fetchServiceHistory(),
      throwsA(isA<InvalidDataFailure>()),
    );
  });

  test('status mengikuti hari kalender, bukan jam', () {
    final document = VehicleDocument(
      name: 'STNK',
      number: '1',
      expiresOn: DateTime(2027, 3, 31),
    );
    DocumentStatus on(DateTime today) => document.statusOn(today);

    expect(on(DateTime(2027, 2, 28, 23)), DocumentStatus.valid);
    expect(on(DateTime(2027, 3, 1)), DocumentStatus.expiringSoon);
    expect(on(DateTime(2027, 3, 31, 23, 59)), DocumentStatus.expiringSoon);
    expect(on(DateTime(2027, 4, 1)), DocumentStatus.expired);
  });
}
