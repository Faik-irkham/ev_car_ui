import 'dart:async';

import 'package:ev_car_ui/app/app.dart';
import 'package:ev_car_ui/app/router/app_router.dart';
import 'package:ev_car_ui/app/router/app_routes.dart';
import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/my_car/presentation/widgets/car_illustration.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeVehicleDataSource vehicle;

  setUp(() => vehicle = FakeVehicleDataSource());

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(402, 1400),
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

  bool lightsOn(WidgetTester tester) =>
      tester.widget<CarIllustration>(find.byType(CarIllustration)).areLightsOn;

  testWidgets('menampilkan status dan identitas mobil', (tester) async {
    await open(tester);
    for (final text in [
      '24 °C',
      '2,4 bar',
      'Terkunci',
      'Tertutup',
      'Tidak dicolok',
      'CONTOH00000000001',
      '97% dari kapasitas saat baru',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('menyalin nomor rangka', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester);

    await tester.tap(find.byTooltip('Salin nomor rangka'));
    await tester.pumpAndSettle();
    expect(copied, 'CONTOH00000000001');
    expect(find.text('Nomor rangka disalin.'), findsOneWidget);
  });

  testWidgets('mode lampu berubah setelah mobil mengonfirmasi', (tester) async {
    await open(tester);
    await tester.tap(find.text('Kontrol'));
    await tester.pumpAndSettle();
    expect(find.text('Menyala sendiri saat gelap'), findsOneWidget);
    vehicle.gate = Completer();

    final onSegment = find.descendant(
      of: find.byWidgetPredicate((w) => w is SegmentedButton),
      matching: find.text('Menyala'),
    );
    await tester.tap(onSegment);
    await tester.pump();
    expect(find.text('Mengirim'), findsOneWidget);
    expect(lightsOn(tester), isFalse);

    vehicle.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Menyala terus'), findsOneWidget);
    expect(lightsOn(tester), isTrue);
  });

  testWidgets('lampu gagal diubah memunculkan pesan', (tester) async {
    await open(tester);
    await tester.tap(find.text('Kontrol'));
    await tester.pumpAndSettle();
    vehicle.failure = const ConnectionFailure();

    await tester.tap(find.text('Mati').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Lampu gagal diubah'), findsOneWidget);
    expect(find.text('Menyala sendiri saat gelap'), findsOneWidget);
  });

  testWidgets('kunci yang dibuka di sini ikut berubah di Beranda', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Kontrol'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka kunci'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak terkunci'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Mobil tidak terkunci'), findsOneWidget);
  });

  testWidgets('kontras, label, dan area sentuh terpenuhi', (tester) async {
    await open(tester);
    for (final tab in ['Ringkasan', 'Kontrol']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    }
  });

  testWidgets('kap terbuka dan pengisi daya tercolok terlihat', (tester) async {
    vehicle.overrides = {
      'is_hood_open': true,
      'battery': {
        'level_percent': 72,
        'health_percent': 97,
        'range_km': 352,
        'is_plugged_in': true,
      },
    };
    await open(tester);

    expect(
      find.bySemanticsLabel('Ilustrasi mobil tampak atas'),
      findsOneWidget,
    );
    expect(find.text('Terbuka'), findsOneWidget);
    expect(find.text('Dicolok'), findsOneWidget);
    expect(
      tester.widget<CarIllustration>(find.byType(CarIllustration)).isHoodOpen,
      isTrue,
    );
  });

  testWidgets('tab memudar, atau langsung berganti saat Reduce Motion', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester);

    await tester.tap(find.text('Kontrol'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Nomor pelat'), findsOneWidget);
    expect(find.text('Lampu depan'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Nomor pelat'), findsNothing);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ringkasan'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Nomor pelat'), findsOneWidget);
    expect(find.text('Lampu depan'), findsNothing);
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('tidak overflow di lebar 320 dengan teks ${scale}x', (
      tester,
    ) async {
      await open(tester, size: const Size(320, 2800), textScale: scale);
      await tester.ensureVisible(find.text('Kontrol'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kontrol'));
      await tester.pumpAndSettle();
      expect(find.text('Lampu depan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
