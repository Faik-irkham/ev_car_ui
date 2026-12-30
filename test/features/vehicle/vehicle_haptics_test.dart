import 'package:ev_car_ui/app/app.dart';
import 'package:ev_car_ui/core/error/failure.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  testWidgets('bergetar saat mobil mengonfirmasi, bukan saat gagal', (
    tester,
  ) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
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
    final vehicle = FakeVehicleDataSource();
    await tester.pumpWidget(
      KelanaApp(dependencies: fakeDependencies(vehicle: vehicle)),
    );
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);

    await tester.tap(find.text('Kunci'));
    await tester.pumpAndSettle();
    expect(haptics, ['HapticFeedbackType.mediumImpact']);

    vehicle.failure = const ConnectionFailure();
    await tester.tap(find.text('Kunci'));
    await tester.pumpAndSettle();
    expect(haptics, hasLength(1));
  });
}
