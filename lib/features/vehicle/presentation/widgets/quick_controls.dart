import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/large_text.dart';
import '../cubit/vehicle_cubit.dart';
import '../cubit/vehicle_state.dart';
import 'confirm_unlock.dart';

/// Kunci, AC, dan alarm dalam satu baris, tepat di bawah mobil di Beranda.
class QuickControls extends StatelessWidget {
  const QuickControls({super.key, required this.state});

  final VehicleReady state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VehicleCubit>();
    final vehicle = state.vehicle;
    final controls = [
      _RoundControl(
        icon: vehicle.isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
        label: 'Kunci',
        status: vehicle.isLocked ? 'Terkunci' : 'Terbuka',
        isOn: vehicle.isLocked,
        isPending: state.isPending(VehicleAction.lock),
        onTap: () => toggleLockWithConfirmation(context, vehicle),
      ),
      _RoundControl(
        icon: Icons.ac_unit_rounded,
        label: 'AC',
        status: vehicle.isClimateOn ? 'Menyala' : 'Mati',
        isOn: vehicle.isClimateOn,
        isPending: state.isPending(VehicleAction.climate),
        onTap: cubit.toggleClimate,
      ),
      _RoundControl(
        icon: Icons.shield_rounded,
        label: 'Alarm',
        status: vehicle.isAlarmOn ? 'Menyala' : 'Mati',
        isOn: vehicle.isAlarmOn,
        isPending: state.isPending(VehicleAction.alarm),
        onTap: cubit.toggleAlarm,
      ),
    ];
    if (usesLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: controls,
      );
    }
    return Row(
      children: [for (final control in controls) Expanded(child: control)],
    );
  }
}

class _RoundControl extends StatefulWidget {
  const _RoundControl({
    required this.icon,
    required this.label,
    required this.status,
    required this.isOn,
    required this.isPending,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String status;
  final bool isOn;
  final bool isPending;
  final VoidCallback onTap;

  @override
  State<_RoundControl> createState() => _RoundControlState();
}

class _RoundControlState extends State<_RoundControl> {
  static const _diameter = 68.0;

  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.stateChange;
    final button = AnimatedScale(
      scale: _isPressed ? 0.92 : 1,
      duration: duration,
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: duration,
        width: _diameter,
        height: _diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.isOn ? colors.primary : colors.surfaceContainerHigh,
        ),
        child: Icon(
          widget.icon,
          size: 28,
          color: widget.isOn ? colors.onPrimary : colors.onSurface,
        ),
      ),
    );
    final isStacked = !usesLargeText(context);
    final text = Column(
      crossAxisAlignment: isStacked
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: theme.textTheme.labelLarge),
        // Mengecil sedikit di layar sempit agar kata tidak terpotong.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.isPending ? 'Mengirim' : widget.status,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        toggled: widget.isOn,
        enabled: !widget.isPending,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            onHighlightChanged: (isPressed) =>
                setState(() => _isPressed = isPressed),
            onTap: widget.isPending ? null : widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: isStacked
                  ? Column(
                      children: [
                        button,
                        const SizedBox(height: AppSpacing.sm),
                        text,
                      ],
                    )
                  : Row(
                      children: [
                        button,
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: text),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
