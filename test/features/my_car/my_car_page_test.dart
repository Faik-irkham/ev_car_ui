import 'dart:async';

import 'package:ev_car_ui/app/app.dart';
import 'package:ev_car_ui/app/router/app_router.dart';
import 'package:ev_car_ui/app/router/app_routes.dart';
import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/vehicle/presentation/widgets/car_illustration.dart';
import 'package:ev_car_ui/features/my_car/presentation/widgets/car_part_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/clipboard.dart';
import '../../helpers/fakes.dart';

const _parts = ['Lampu', 'Kabin', 'Ban', 'Kap', 'Kunci', 'Daya'];

void main() {
  late FakeVehicleDataSource vehicle;

  setUp(() {
    vehicle = FakeVehicleDataSource();
    WidgetController.hitTestWarningShouldBeFatal = true;
  });
  tearDown(() => WidgetController.hitTestWarningShouldBeFatal = false);

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(402, 874),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      KelanaApp(
        dependencies: fakeDependencies(vehicle: vehicle),
        router: createAppRouter(initialLocation: AppRoutes.myCar),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder part(String label) =>
      find.descendant(of: find.byType(CarPartBar), matching: find.text(label));

  Future<void> select(WidgetTester tester, String label) async {
    if (!part(label).hitTestable().tryEvaluate()) {
      // Di layar pendek, bilahnya ikut tergulir dan bisa tertutup navbar.
      final scrollable = find.byType(Scrollable).first;
      tester.state<ScrollableState>(scrollable).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(part(label), 100, scrollable: scrollable);
      await Scrollable.ensureVisible(
        tester.element(part(label)),
        alignment: 0.4,
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(part(label));
    await tester.pumpAndSettle();
  }

  CarIllustration car(WidgetTester tester) =>
      tester.widget(find.byType(CarIllustration));

  testWidgets('menampilkan status tiap bagian dan identitas mobil', (
    tester,
  ) async {
    await open(tester, size: const Size(402, 1400));
    for (final text in [
      'Otomatis',
      '24 °C',
      '2,4 bar',
      'Tertutup',
      'Terkunci',
      '72%',
      'CONTOH00000000001',
      '97% dari kapasitas saat baru',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('mobil tetap terlihat saat isi halaman digulir', (tester) async {
    await open(tester);
    final before = tester.getRect(find.byType(CarIllustration));

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Buka kunci').hitTestable(), findsNothing);
    expect(tester.getRect(find.byType(CarIllustration)), before);

    // Memilih bagian membawa kontrolnya kembali terlihat.
    await select(tester, 'Kap');
    expect(find.text('Buka kap').hitTestable(), findsOneWidget);
  });

  testWidgets('tiap kontrol terlihat bersama mobil tanpa menggulir', (
    tester,
  ) async {
    await open(tester, size: const Size(375, 667));
    for (final (label, control) in [
      ('Lampu', find.byWidgetPredicate((w) => w is SegmentedButton)),
      ('Kabin', find.byType(Switch)),
      ('Kap', find.text('Buka kap')),
      ('Kunci', find.text('Buka kunci')),
    ]) {
      await select(tester, label);
      expect(control.hitTestable(), findsOneWidget, reason: label);
      expect(find.byType(CarIllustration).hitTestable(), findsOneWidget);
    }
  });

  testWidgets('kap dibuka dan ditutup dari aplikasi', (tester) async {
    await open(tester);
    await select(tester, 'Kap');
    expect(car(tester).isHoodOpen, isFalse);

    await tester.tap(find.text('Buka kap'));
    await tester.pumpAndSettle();
    expect(car(tester).isHoodOpen, isTrue);
    expect(find.text('Kap terbuka'), findsOneWidget);

    vehicle.failure = const ConnectionFailure();
    await tester.tap(find.text('Tutup kap'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kap gagal digerakkan'), findsOneWidget);
    expect(car(tester).isHoodOpen, isTrue);
  });

  testWidgets('mode lampu berubah setelah mobil mengonfirmasi', (tester) async {
    await open(tester);
    await select(tester, 'Lampu');
    expect(find.text('Menyala sendiri saat gelap'), findsOneWidget);
    vehicle.gate = Completer();

    await tester.tap(find.text('Menyala'));
    await tester.pump();
    expect(find.text('Mengirim'), findsOneWidget);
    expect(car(tester).areLightsOn, isFalse);

    vehicle.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Menyala terus'), findsOneWidget);
    expect(car(tester).areLightsOn, isTrue);
  });

  testWidgets('AC dan alarm diatur dari bagiannya', (tester) async {
    await open(tester);
    await select(tester, 'Kabin');
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Menyala'), findsOneWidget);

    await select(tester, 'Kunci');
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Mati'), findsOneWidget);
  });

  testWidgets('kunci yang dibuka di sini ikut berubah di Beranda', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Buka kunci'));
    await tester.pumpAndSettle();
    expect(find.text('Mobil tidak terkunci'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Terbuka'), findsOneWidget);
  });

  testWidgets('pilihan dilepas lewat ketukan ulang atau tombolnya', (
    tester,
  ) async {
    await open(tester);
    await select(tester, 'Kap');
    expect(
      tester.getSemantics(part('Kap')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    await select(tester, 'Kap');
    expect(find.text('Buka kap'), findsNothing);

    await select(tester, 'Ban');
    expect(find.text('Tekanan ban'), findsOneWidget);
    await tester.tap(find.byTooltip('Lihat seluruh mobil'));
    await tester.pumpAndSettle();
    expect(find.text('Tekanan ban'), findsNothing);
    expect(find.byTooltip('Lihat seluruh mobil'), findsNothing);
  });

  testWidgets('pengisi daya yang tercolok terlihat', (tester) async {
    vehicle.overrides = {
      'battery': {
        'level_percent': 72,
        'health_percent': 97,
        'range_km': 352,
        'is_plugged_in': true,
      },
    };
    await open(tester);
    await select(tester, 'Daya');
    expect(find.text('Pengisi daya terhubung'), findsOneWidget);
    expect(find.text('72%, sekitar 352 km'), findsOneWidget);
  });

  testWidgets('menyalin nomor rangka', (tester) async {
    final copied = recordClipboard(tester);
    await open(tester, size: const Size(402, 1400));

    await tester.tap(find.byTooltip('Salin nomor rangka'));
    await tester.pumpAndSettle();
    expect(copied, ['CONTOH00000000001']);
    expect(find.text('Nomor rangka disalin.'), findsOneWidget);
  });

  testWidgets('kontras, label, dan area sentuh terpenuhi', (tester) async {
    await open(tester, size: const Size(402, 1400));
    for (final label in _parts) {
      await select(tester, label);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    }
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 700), 1.3),
    (const Size(320, 700), 2.0),
    (const Size(874, 402), 1.0),
  ]) {
    testWidgets('tidak overflow di $size dengan teks ${scale}x', (
      tester,
    ) async {
      await open(tester, size: size, textScale: scale);
      for (final label in _parts) {
        await select(tester, label);
        expect(tester.takeException(), isNull, reason: label);
      }
    });
  }
}
