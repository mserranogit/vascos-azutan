import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Tema Material 3 «Piedra y Tierra» para Android en modo claro de alto contraste.
final class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final textTheme = AppTypography.buildTextTheme();
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.brandTerracotta,
      onPrimary: AppColors.inkOnBrand,
      primaryContainer: AppColors.brandTerracottaSoft,
      onPrimaryContainer: AppColors.inkPrimary,
      secondary: AppColors.brandOlive,
      onSecondary: AppColors.inkOnBrand,
      secondaryContainer: AppColors.brandOliveSoft,
      onSecondaryContainer: AppColors.inkPrimary,
      tertiary: AppColors.brandGold,
      onTertiary: AppColors.inkOnBrand,
      tertiaryContainer: AppColors.brandGoldSoft,
      onTertiaryContainer: AppColors.inkPrimary,
      error: AppColors.statusAlert,
      onError: AppColors.inkOnBrand,
      errorContainer: AppColors.statusAlertSoft,
      onErrorContainer: AppColors.statusAlert,
      surface: AppColors.surfaceCanvas,
      onSurface: AppColors.inkPrimary,
      onSurfaceVariant: AppColors.inkSecondary,
      outline: AppColors.surfaceStroke,
      outlineVariant: AppColors.surfaceMuted,
      surfaceContainerLowest: AppColors.surfaceCard,
      surfaceContainerLow: AppColors.surfaceCard,
      surfaceContainer: AppColors.surfaceMuted,
      surfaceContainerHigh: Color(0xFFE3D9C7),
      surfaceContainerHighest: Color(0xFFDAD0BE),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surfaceCanvas,
      textTheme: textTheme,
      fontFamily: AppTypography.bodyFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfaceCanvas,
        foregroundColor: AppColors.inkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          side: const BorderSide(color: AppColors.surfaceStroke),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceCard,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: AppColors.inkPrimary.withValues(alpha: 0.08),
        indicatorColor: AppColors.brandTerracottaSoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: AppTypography.bodyFamily,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.brandTerracotta
                : AppColors.inkSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected
                ? AppColors.brandTerracotta
                : AppColors.inkSecondary,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            AppConstants.minTouchTarget,
            AppConstants.minTouchTarget,
          ),
          backgroundColor: AppColors.brandTerracotta,
          foregroundColor: AppColors.inkOnBrand,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusButton),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            AppConstants.minTouchTarget,
            AppConstants.minTouchTarget,
          ),
          foregroundColor: AppColors.inkPrimary,
          side: const BorderSide(color: AppColors.surfaceStroke),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusButton),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceMuted,
        selectedColor: AppColors.brandTerracottaSoft,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium!,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.surfaceStroke,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
