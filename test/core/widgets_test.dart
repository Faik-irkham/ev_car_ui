import 'package:ev_car_ui/core/theme/app_theme.dart';
import 'package:ev_car_ui/core/widgets/circle_icon_button.dart';
import 'package:ev_car_ui/core/widgets/surface_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.dark,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('CircleIconButton punya label dan area sentuh cukup', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        CircleIconButton(
          icon: Icons.lock_rounded,
          label: 'Kunci mobil',
          onPressed: () => taps++,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Kunci mobil'));
    expect(taps, 1);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('SurfaceCard meneruskan ketukan', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(SurfaceCard(onTap: () => taps++, child: const Text('Kartu'))),
    );

    await tester.tap(find.text('Kartu'));
    expect(taps, 1);
  });
}
