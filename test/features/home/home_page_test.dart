import 'dart:async';

import 'package:ev_car_ui/app/app.dart';
import 'package:ev_car_ui/core/error/failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeVehicleDataSource vehicle;
  late FakeTripDataSource trip;

  setUp(() {
    vehicle = FakeVehicleDataSource();
    trip = FakeTripDataSource();
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(402, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      KelanaApp(
        dependencies: fakeDependencies(vehicle: vehicle, trip: trip),
      ),
    );
  }

  testWidgets('menampilkan mobil dan perjalanan terakhir', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();

    for (final text in [
      'Data contoh',
      '352',
      'Baterai 72%',
      'Terkunci',
      '12 m',
      'Kantor ke Rumah',
      '10,2 km',
      '34 menit',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('membuka kunci menunggu konfirmasi mobil', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    vehicle.gate = Completer();

    await tester.tap(find.text('Kunci'));
    await tester.pump();
    expect(find.text('Mengirim'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);

    vehicle.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Terbuka'), findsOneWidget);
  });

  testWidgets('ketukan pada AC dan alarm mengubah status', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.text('Menyala'), findsOneWidget);

    await tester.tap(find.text('AC'));
    await tester.pumpAndSettle();
    expect(find.text('Menyala'), findsNWidgets(2));

    await tester.tap(find.text('Alarm'));
    await tester.pumpAndSettle();
    expect(find.text('Mati'), findsOneWidget);
  });

  testWidgets('perintah gagal memunculkan pesan', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    vehicle.failure = const ConnectionFailure();

    await tester.tap(find.text('Kunci'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kunci mobil gagal diubah'), findsOneWidget);
    expect(find.text('Terkunci'), findsOneWidget);
  });

  testWidgets('memuat, gagal, lalu coba lagi', (tester) async {
    vehicle.failure = const ConnectionFailure();
    trip.failure = const ConnectionFailure();
    await open(tester);
    expect(find.text('Menghubungi mobil'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Status mobil tidak tersedia'), findsOneWidget);
    expect(find.text('Perjalanan terakhir tidak tersedia'), findsOneWidget);

    vehicle.failure = null;
    await tester.tap(find.text('Coba lagi').first);
    await tester.pumpAndSettle();
    expect(find.text('352'), findsOneWidget);

    trip.failure = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Kantor ke Rumah'), findsOneWidget);
  });

  testWidgets('belum ada perjalanan', (tester) async {
    trip.isEmpty = true;
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada perjalanan'), findsOneWidget);
  });

  testWidgets('kontras, label, dan area sentuh terpenuhi', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  });

  testWidgets('tarik ke bawah memuat ulang mobil dan perjalanan', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();

    vehicle.overrides = {'parked_distance_meters': 1500};
    await tester.fling(find.byType(ListView), const Offset(0, 600), 1000);
    await tester.pumpAndSettle();

    expect(vehicle.fetchCount, 2);
    expect(trip.fetchCount, 2);
    expect(find.text('1,5 km'), findsOneWidget);
  });

  testWidgets('muat ulang gagal mempertahankan status terakhir', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();

    vehicle.failure = const ConnectionFailure();
    await tester.fling(find.byType(ListView), const Offset(0, 600), 1000);
    await tester.pumpAndSettle();

    expect(find.textContaining('Data gagal diperbarui'), findsOneWidget);
    expect(find.text('352'), findsOneWidget);
  });

  testWidgets('pembaca layar mendapat nama dan status kontrol', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();

    final alarm = tester.getSemantics(find.text('Alarm'));
    expect(alarm.label, allOf(contains('Alarm'), contains('Menyala')));
    expect(
      alarm,
      isSemantics(isButton: true, isToggled: true, hasTapAction: true),
    );
    expect(
      find.bySemanticsLabel('Sketsa rute dari Kantor ke Rumah'),
      findsOneWidget,
    );
  });
}
