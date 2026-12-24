/// Constantes globales de «Piedras de Toledo».
final class AppConstants {
  const AppConstants._();

  static const String appName = 'Piedras de Toledo';
  static const String appSubtitle = 'Guía arqueológica offline · La Jara';

  // Rutas de assets (se poblarán en Fase 2).
  static const String dataDir = 'assets/data/';
  static const String routesDir = 'assets/data/routes/';
  static const String audioDir = 'assets/audio/';
  static const String mapsDir = 'assets/maps/';
  static const String mbtilesTopoAssetPath = 'assets/maps/toledo_jara.mbtiles';
  static const String mbtilesStreetsAssetPath =
      'assets/maps/toledo_jara_streets.mbtiles';
  static const String mbtilesSatelliteAssetPath =
      'assets/maps/toledo_jara_satellite.mbtiles';

  // Espaciado base (grid de 8 dp).
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 20;
  static const double space2xl = 24;
  static const double space3xl = 32;

  // Radios de borde.
  static const double radiusCard = 16;
  static const double radiusButton = 14;
  static const double radiusMiniPlayer = 18;
  static const double radiusPill = 999;

  // Tamaño mínimo táctil recomendado en campo (dp).
  static const double minTouchTarget = 48;
}
