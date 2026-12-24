import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tipografía offline empaquetada en assets/fonts/.
/// Títulos editoriales: Playfair Display.
/// Cuerpo y controles: Plus Jakarta Sans.
final class AppTypography {
  const AppTypography._();

  static const String displayFamily = 'PlayfairDisplay';
  static const String bodyFamily = 'PlusJakartaSans';

  static TextTheme buildTextTheme() {
    return const TextTheme(
      displaySmall: TextStyle(
        fontFamily: displayFamily,
        fontSize: 30,
        height: 1.18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: AppColors.inkPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFamily,
        fontSize: 24,
        height: 1.22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: AppColors.inkPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFamily,
        fontSize: 20,
        height: 1.26,
        fontWeight: FontWeight.w600,
        color: AppColors.inkPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 17,
        height: 1.32,
        fontWeight: FontWeight.w600,
        color: AppColors.inkPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: AppColors.inkPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 1.55,
        fontWeight: FontWeight.w400,
        color: AppColors.inkPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: AppColors.inkSecondary,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 12.5,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: AppColors.inkSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: AppColors.inkPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
        color: AppColors.inkSecondary,
      ),
    );
  }

  /// Estilo numérico tabular para duraciones, distancias y coordenadas.
  static const TextStyle tabularNumber = TextStyle(
    fontFamily: bodyFamily,
    fontFeatures: [FontFeature.tabularFigures()],
    fontWeight: FontWeight.w600,
  );
}
