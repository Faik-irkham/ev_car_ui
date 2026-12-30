import 'package:ev_car_ui/app/app.dart';
import 'package:ev_car_ui/app/router/app_router.dart';
import 'package:ev_car_ui/app/router/app_routes.dart';
import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/account/domain/entities/user_profile.dart';
import 'package:ev_car_ui/features/settings/domain/entities/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeVehicleDataSource vehicle;
  late FakeAccountDataSource account;
  late FakeSettingsRepository settings;

  setUp(() {
    vehicle = FakeVehicleDataSource();
    account = FakeAccountDataSource();
    settings = FakeSettingsRepository();
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = Size(textScale > 1 ? 320 : 402, 1600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      KelanaApp(
        dependencies: fakeDependencies(
          vehicle: vehicle,
          account: account,
          settings: settings,
        ),
        router: createAppRouter(initialLocation: AppRoutes.account),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('satuan psi tersimpan dan berlaku di tab Mobil', (tester) async {
    await open(tester);
    await tester.tap(find.text('psi'));
    await tester.pumpAndSettle();
    expect(settings.saved.pressureUnit, PressureUnit.psi);

    await tester.tap(find.text('Mobil'));
    await tester.pumpAndSettle();
    expect(find.text('35 psi'), findsOneWidget);
  });

  testWidgets('konfirmasi buka kunci bisa dibatalkan atau dilanjutkan', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(settings.saved.confirmUnlock, isTrue);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka kunci'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(vehicle.updateCount, 0);

    await tester.tap(find.text('Buka kunci'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Buka kunci'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mobil tidak terkunci'), findsOneWidget);

    await tester.tap(find.text('Kunci'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Mobil terkunci'), findsOneWidget);
  });

  testWidgets('lisensi terbuka dan bisa kembali', (tester) async {
    await open(tester);
    await tester.tap(find.text('Lisensi perangkat lunak'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);
  });

  testWidgets('pengaturan tetap bisa dipakai saat profil gagal', (
    tester,
  ) async {
    account.failure = const ConnectionFailure();
    await open(tester);
    expect(find.text('Profil tidak tersedia'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);

    account.failure = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Pengguna Contoh'), findsOneWidget);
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

  test('inisial diambil dari dua kata pertama', () {
    String initials(String name) => UserProfile(name: name, email: '').initials;
    expect(initials('Pengguna Contoh Tiga'), 'PC');
    expect(initials('  budi '), 'B');
    expect(initials(''), '');
  });
}
