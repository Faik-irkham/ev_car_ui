import '../../../core/format/number_text.dart';
import '../domain/entities/app_settings.dart';

const _psiPerBar = 14.5038;

String formatPressure(double bar, PressureUnit unit) => switch (unit) {
  PressureUnit.bar => '${formatNumber(bar)} bar',
  PressureUnit.psi => '${(bar * _psiPerBar).round()} psi',
};
