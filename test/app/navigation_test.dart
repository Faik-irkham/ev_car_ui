import 'package:ev_car_ui/app/app.dart';
import 'package:ev_car_ui/app/router/app_router.dart';
import 'package:ev_car_ui/core/widgets/app_nav_bar.dart';
import 'package:ev_car_ui/core/widgets/lane_mark.dart';
import 'package:ev_car_ui/features/home/presentation/pages/home_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

Finder _tab(String label) =>
    find.descendant(of: find.byType(AppNavBar), matching: find.text(label));

void main() {
  testWidgets('setiap tab membuka halamannya', (tester) async {
    await tester.pumpWidget(KelanaApp(dependencies: fakeDependencies()));
    await tester.pumpAndSettle();
    expect(find.text('352'), findsOneWidget);

    for (final (label, content) in [
      ('Mobil', 'Pilih bagian mobil'),
      ('Dokumen', 'Riwayat servis'),
      ('Akun', 'Pengaturan'),
      ('Beranda', '352'),
    ]) {
      await tester.tap(_tab(label));
      await tester.pumpAndSettle();
      expect(find.textContaining(content), findsOneWidget);

      final marker = find.descendant(
        of: find.byType(AppNavBar),
        matching: find.byType(LaneMark),
      );
      expect(
        tester.getCenter(marker).dx,
        moreOrLessEquals(tester.getCenter(_tab(label)).dx, epsilon: 1),
      );
    }
  });

  testWidgets('tab dapat dibuka dengan keyboard', (tester) async {
    await tester.pumpWidget(KelanaApp(dependencies: fakeDependencies()));
    await tester.pumpAndSettle();

    Focus.of(tester.element(_tab('Mobil'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.textContaining('Pilih bagian mobil'), findsOneWidget);
  });

  testWidgets('rute tak dikenal bisa kembali ke Beranda', (tester) async {
    await tester.pumpWidget(
      KelanaApp(
        dependencies: fakeDependencies(),
        router: createAppRouter(initialLocation: '/tidak-ada'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);

    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('352'), findsOneWidget);
  });

  // go_router hanya mengenali MaterialApp dari material_ui. Dengan
  // flutter/material.dart, transisi dan swipe-back iOS hilang tanpa error.
  testWidgets('rute memakai transisi Material', (tester) async {
    await tester.pumpWidget(KelanaApp(dependencies: fakeDependencies()));
    await tester.pumpAndSettle();

    final route = ModalRoute.of(tester.element(find.byType(HomePage)));
    expect(route?.settings, isA<MaterialPage<void>>());
  });

  testWidgets('tidak overflow di iPhone SE dengan teks besar', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(KelanaApp(dependencies: fakeDependencies()));
    await tester.pumpAndSettle();
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
    expect(find.text('Baterai terpakai'), findsOneWidget);
  });
}
