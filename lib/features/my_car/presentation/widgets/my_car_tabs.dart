import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/state_fade.dart';
import '../../../vehicle/presentation/cubit/vehicle_state.dart';
import 'controls_tab.dart';
import 'overview_tab.dart';

class MyCarTabs extends StatefulWidget {
  const MyCarTabs({super.key, required this.state});

  final VehicleReady state;

  @override
  State<MyCarTabs> createState() => _MyCarTabsState();
}

class _MyCarTabsState extends State<MyCarTabs>
    with SingleTickerProviderStateMixin {
  late final _controller = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabBar(
          controller: _controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Ringkasan'),
            Tab(text: 'Kontrol'),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // TabBarView butuh tinggi tetap, sedangkan isi tab ini ikut bergulir
        // bersama halaman.
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => StateFade(
            stateKey: _controller.index,
            child: _controller.index == 0
                ? OverviewTab(vehicle: widget.state.vehicle)
                : ControlsTab(state: widget.state),
          ),
        ),
      ],
    );
  }
}
