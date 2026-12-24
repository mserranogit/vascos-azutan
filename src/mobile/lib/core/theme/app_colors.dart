import 'package:material_ui/material_ui.dart';

/// Paleta semántica «Piedra y Tierra» optimizada para lectura a pleno sol.
final class AppColors {
  const AppColors._();

  // Superficies cálidas de caliza y papel editorial.
  static const Color surfaceCanvas = Color(0xFFF6F2EA);
  static const Color surfaceCard = Color(0xFFFFFCF7);
  static const Color surfaceMuted = Color(0xFFEAE2D3);
  static const Color surfaceStroke = Color(0xFFDAD0BE);

  // Tintas de alto contraste.
  static const Color inkPrimary = Color(0xFF231E18);
  static const Color inkSecondary = Color(0xFF574D42);
  static const Color inkOnBrand = Color(0xFFFFFCF7);

  // Acentos arqueológicos y territoriales.
  static const Color brandTerracotta = Color(0xFF9A462B); // Almagra / cerámica
  static const Color brandTerracottaSoft = Color(0xFFF4E3DF);
  static const Color brandOlive = Color(0xFF3B4D36); // Dehesa / rutas
  static const Color brandOliveSoft = Color(0xFFE3E8DF);
  static const Color brandGold = Color(0xFFA47E35); // Patrimonio / BIC
  static const Color brandGoldSoft = Color(0xFFF3EBDA);

  // Estados y etiquetas obligatorias.
  static const Color statusAlert = Color(0xFF8F2D20);
  static const Color statusAlertSoft = Color(0xFFF4E3DF);
  static const Color badgeRealPhoto = Color(0xFF2E4735);
  static const Color badgeAiRecreation = Color(0xFF3D354B);
  static const Color badgeDiagram = Color(0xFF474139);
}
