import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_dimens.dart';

abstract final class AppTheme {
  static const _fontFamily = 'PlusJakartaSans';

  static const _colorScheme = ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    secondary: AppColors.surfaceRaised,
    onSecondary: AppColors.textPrimary,
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surfaceRaised,
    outline: AppColors.outline,
    error: AppColors.error,
    onError: AppColors.onError,
  );

  static const _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 168,
      height: 0.95,
      fontWeight: FontWeight.w800,
      letterSpacing: -10,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
    ),
    titleMedium: TextStyle(
      fontSize: 17,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    // w400 tampak terlalu tipis di iOS pada latar gelap.
    bodyMedium: TextStyle(
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w500,
    ),
    labelLarge: TextStyle(
      fontSize: 15,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
  );

  static final _focusRing = WidgetStateProperty.resolveWith<BorderSide?>(
    (states) => states.contains(WidgetState.focused)
        ? const BorderSide(color: AppColors.textPrimary, width: 2)
        : null,
  );

  static ThemeData get dark => ThemeData(
    colorScheme: _colorScheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: _fontFamily,
    textTheme: _textTheme,
    focusColor: AppColors.accent.withValues(alpha: 0.3),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, AppSizes.minTapTarget),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ).copyWith(side: _focusRing),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.outline),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      titleTextStyle: _textTheme.titleMedium?.copyWith(
        fontFamily: _fontFamily,
        color: AppColors.textPrimary,
      ),
      contentTextStyle: _textTheme.bodyMedium?.copyWith(
        fontFamily: _fontFamily,
        color: AppColors.textSecondary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceRaised,
      contentTextStyle: _textTheme.bodyMedium?.copyWith(
        fontFamily: _fontFamily,
        color: AppColors.textPrimary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, AppSizes.minTapTarget),
        foregroundColor: AppColors.textPrimary,
        selectedForegroundColor: AppColors.onAccent,
        selectedBackgroundColor: AppColors.accent,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        side: const BorderSide(color: AppColors.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.textPrimary,
      unselectedLabelColor: AppColors.textSecondary,
      dividerColor: AppColors.outline,
      indicator: const UnderlineTabIndicator(
        borderSide: BorderSide(color: AppColors.accent, width: 4),
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: ButtonStyle(side: _focusRing)),
  );
}
