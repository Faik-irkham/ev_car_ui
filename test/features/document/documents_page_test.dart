import 'package:ev_car_ui/app/app.dart';
import 'package:ev_car_ui/app/router/app_router.dart';
import 'package:ev_car_ui/app/router/app_routes.dart';
import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/core/theme/app_theme.dart';
import 'package:ev_car_ui/features/document/domain/entities/vehicle_document.dart';
import 'package:ev_car_ui/features/document/presentation/widgets/documents_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/clipboard.dart';
import '../../helpers/fakes.dart';

void main() {
  late FakeDocumentDataSource source;

  setUp(() => source = FakeDocumentDataSource());

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = Size(textScale > 1 ? 320 : 402, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      KelanaApp(
        dependencies: fakeDependencies(document: source),
        router: createAppRouter(initialLocation: AppRoutes.documents),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mengutamakan dokumen yang segera habis', (tester) async {
    await open(tester);
    expect(find.text('Pajak tahunan habis 12 hari lagi'), findsOneWidget);
    expect(find.text('Asuransi'), findsOneWidget);
    expect(find.text('Rotasi ban dan pemeriksaan rem'), findsOneWidget);
    expect(find.text('Bengkel Contoh, 18.240 km'), findsOneWidget);
  });

  testWidgets('nomor dokumen bisa disalin', (tester) async {
    final copied = recordClipboard(tester);
    await open(tester);
    await tester.tap(find.byTooltip('Salin nomor STNK'));
    await tester.pumpAndSettle();
    expect(copied, ['CONTOH-STNK-01']);
    expect(find.text('Nomor STNK disalin.'), findsOneWidget);
  });

  testWidgets('kosong', (tester) async {
    source.isEmpty = true;
    await open(tester);
    expect(find.text('Belum ada dokumen'), findsOneWidget);
    expect(find.text('Belum ada servis'), findsOneWidget);
  });

  testWidgets('gagal, lalu coba lagi', (tester) async {
    source.failure = const ConnectionFailure();
    await open(tester);
    expect(find.text('Dokumen mobil tidak tersedia'), findsOneWidget);
    expect(find.text('Riwayat servis tidak tersedia'), findsOneWidget);

    source.failure = null;
    await tester.tap(find.text('Coba lagi').first);
    await tester.pumpAndSettle();
    expect(find.text('Asuransi'), findsOneWidget);
  });

  testWidgets('muat ulang gagal memberi tahu dan data tetap ada', (
    tester,
  ) async {
    await open(tester);
    source.failure = const ConnectionFailure();
    await tester.fling(find.byType(ListView), const Offset(0, 900), 1000);
    await tester.pumpAndSettle();
    expect(find.textContaining('Data gagal diperbarui'), findsOneWidget);
    expect(find.text('Asuransi'), findsOneWidget);
  });

  testWidgets('kontras, label, dan area sentuh terpenuhi', (tester) async {
    await open(tester);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  });

  testWidgets('tidak overflow di lebar 320 dengan teks 2x', (tester) async {
    await open(tester, textScale: 2);
    expect(tester.takeException(), isNull);
  });

  for (final (expiresOn, summary) in [
    (DateTime(2027, 1, 10), 'STNK habis hari ini'),
    (DateTime(2027, 1, 9), 'STNK sudah habis'),
    (DateTime(2028, 1, 10), 'Semua dokumen masih berlaku'),
  ]) {
    testWidgets('ringkasan: $summary', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: DocumentsSection(
              documents: [
                VehicleDocument(
                  name: 'STNK',
                  number: '1',
                  expiresOn: expiresOn,
                ),
              ],
              today: DateTime(2027, 1, 10),
            ),
          ),
        ),
      );
      expect(find.text(summary), findsOneWidget);
    });
  }
}
