import 'dart:math';

import 'package:ev_car_ui/core/theme/app_colors.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  test('teks memenuhi kontras WCAG AA di semua permukaan', () {
    for (final surface in [
      AppColors.background,
      AppColors.surface,
      AppColors.surfaceRaised,
    ]) {
      for (final text in [
        AppColors.textPrimary,
        AppColors.textSecondary,
        AppColors.accent,
        AppColors.error,
      ]) {
        expect(_contrast(text, surface), greaterThanOrEqualTo(4.5));
      }
    }
    expect(
      _contrast(AppColors.onAccent, AppColors.accent),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.onError, AppColors.error),
      greaterThanOrEqualTo(4.5),
    );
  });
}
