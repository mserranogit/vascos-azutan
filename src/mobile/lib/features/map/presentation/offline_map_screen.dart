import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_mbtiles/flutter_map_mbtiles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_navigation.dart';
import '../../../core/widgets/media_kind_badge.dart';
import '../../../core/widgets/visit_alert_banner.dart';
import '../../audio/data/audio_controller.dart';
import '../../sites/data/sites_repository.dart';
import '../../sites/domain/site_models.dart';
import '../data/map_asset_installer.dart';
import '../data/routes_repository.dart';
import '../domain/route_track.dart';

class OfflineMapScreen extends ConsumerStatefulWidget {
  const OfflineMapScreen({super.key});

  @override
  ConsumerState<OfflineMapScreen> createState() => _OfflineMapScreenState();
}

class _OfflineMapScreenState extends ConsumerState<OfflineMapScreen> {
  final MapController _mapController = MapController();
  final Map<MapLayerKind, MbTilesTileProvider> _providers = {};

  MapLayerKind _activeLayer = MapLayerKind.streets;
  bool _showCarRoute = true;
  bool _showWalkRoute = true;
  bool _showSites = true;
  bool _locating = false;
  LatLng? _userLocation;

  static const double _minZoom = 10;
  static const double _maxZoom = 16;

  static final _bounds = LatLngBounds(
    const LatLng(39.50, -5.26),
    const LatLng(39.88, -4.86),
  );

  static const _focusTargets = [
    ('Ruta completa', LatLng(39.760, -5.048), 11.3),
    ('1. Azután', LatLng(39.784167, -5.126389), 15.0),
    ('2. Dolmen', LatLng(39.780606, -5.148400), 15.6),
    ('3. C.I. Navalmoralejo', LatLng(39.738308, -5.144819), 15.6),
    ('4. Vascos', LatLng(39.756, -5.087), 15.2),
    ('5. Belvís', LatLng(39.759414, -4.949536), 14.5),
    ('Sevilleja', LatLng(39.5736, -4.9644), 12.6),
  ];

  void _changeZoom(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(_minZoom, _maxZoom);
    _mapController.move(camera.center, nextZoom);
  }

  @override
  void dispose() {
    for (final p in _providers.values) {
      p.dispose();
    }
    _providers.clear();
    _mapController.dispose();
    super.dispose();
  }

  MbTilesTileProvider _providerFor(
    MapLayerKind kind,
    Map<MapLayerKind, String> paths,
  ) {
    return _providers.putIfAbsent(
      kind,
      () => MbTilesTileProvider.fromPath(
        path: paths[kind]!,
        silenceTileNotFound: true,
      ),
    );
  }

  Future<void> _centerOnUser() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showSnack('El GPS del dispositivo está desactivado.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _showSnack(
          'Permiso de ubicación denegado. El mapa offline sigue operativo.',
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      final target = LatLng(pos.latitude, pos.longitude);
      setState(() => _userLocation = target);
      if (_bounds.contains(target)) {
        _mapController.move(target, 14.5);
      } else {
        _showSnack(
          'Ubicación obtenida, pero está fuera del área del mapa offline de La Jara.',
        );
      }
    } catch (e) {
      _showSnack('No se pudo obtener la posición GPS: $e');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openExternalNav(Site site) =>
      openGoogleMapsDirections(context, site);

  void _showSiteSheet(Site site) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final hero = site.heroImage;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        hero.assetPath,
                        width: 88,
                        height: 68,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              MediaKindBadge(kind: hero.kind),
                              if (site.routeOrder != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandOliveSoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Parada ${site.routeOrder} de 5',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandOlive,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(site.name, style: textTheme.titleLarge),
                          Text(site.chronologyLabel, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spaceMd),
                if (site.coordinates.isApproximate) ...[
                  const VisitAlertBanner(
                    title: 'Marcador aproximado',
                    message:
                        'Señala el núcleo de Sevilleja de la Jara. El grabado exacto de El Barreiro (valle del Riofrío) no publica coordenadas numéricas en el artículo de Alcalibe.',
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                ] else ...[
                  Text(
                    site.visitInfo.warning,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.statusAlert,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                ],
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _openExternalNav(site);
                        },
                        icon: const Icon(Icons.directions_outlined, size: 18),
                        label: const Text('Cómo llegar'),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceSm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          context.push('/site/${site.id}');
                        },
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: const Text('Ver ficha'),
                      ),
                    ),
                  ],
                ),
                if (site.trackIds.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spaceSm),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        context.push('/player/${site.trackIds.first}');
                      },
                      icon: const Icon(Icons.headphones_outlined, size: 18),
                      label: const Text('Escuchar primera audioguía'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRouteSheet(RouteTrack route) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(route.name, style: textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  '${route.distanceKm.toStringAsFixed(1)} km · ${route.durationHint}${route.isSchematic ? " · Trazado orientativo" : ""}',
                  style: AppTypography.tabularNumber.copyWith(
                    color: AppColors.brandOlive,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                VisitAlertBanner(
                  title: route.isWalk ? 'Aviso de recorrido a pie' : 'Aviso vial',
                  message: route.surfaceWarning,
                  icon: route.isWalk
                      ? Icons.hiking_outlined
                      : Icons.directions_car_outlined,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mbtilesAsync = ref.watch(mbtilesPathsProvider);
    final sites = ref.watch(sitesProvider).asData?.value ?? const [];
    final routes = ref.watch(routesProvider).asData?.value ?? const [];
    final hasMiniPlayer = ref.watch(audioControllerProvider).hasActiveTrack;

    return Scaffold(
      body: mbtilesAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Preparando mapas offline (calles, topo y satélite)…'),
            ],
          ),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceXl),
            child: Text('Error al abrir los mapas offline: $e'),
          ),
        ),
        data: (paths) {
          final tileProvider = _providerFor(_activeLayer, paths);
          final isSat = _activeLayer == MapLayerKind.satellite;

          final carRoutes = routes.where((r) => !r.isWalk).toList();
          final walkRoutes = routes.where((r) => r.isWalk).toList();
          final polylines = <Polyline>[
            if (_showCarRoute)
              for (final r in carRoutes) ...[
                Polyline(
                  points: r.points,
                  strokeWidth: isSat ? 7.5 : 6.0,
                  color: Colors.white.withValues(alpha: isSat ? 0.85 : 0.65),
                ),
                Polyline(
                  points: r.points,
                  strokeWidth: 4.5,
                  color: isSat
                      ? const Color(0xFF4ADE80)
                      : AppColors.brandOlive,
                ),
              ],
            if (_showWalkRoute)
              for (final r in walkRoutes) ...[
                Polyline(
                  points: r.points,
                  strokeWidth: 5.5,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
                Polyline(
                  points: r.points,
                  strokeWidth: 3.5,
                  color: isSat
                      ? const Color(0xFFFF8A65)
                      : AppColors.brandTerracotta,
                  pattern: const StrokePattern.dotted(),
                ),
              ],
          ];

          final markers = <Marker>[
            if (_showSites)
              for (final site in sites)
                Marker(
                  point: LatLng(site.coordinates.lat, site.coordinates.lng),
                  width: 48,
                  height: 54,
                  alignment: Alignment.topCenter,
                  child: _SitePin(
                    site: site,
                    onTap: () => _showSiteSheet(site),
                  ),
                ),
            if (_userLocation != null)
              Marker(
                point: _userLocation!,
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F6FEB),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 6),
                    ],
                  ),
                ),
              ),
          ];

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(39.760, -5.048),
                  initialZoom: 11.3,
                  minZoom: _minZoom,
                  maxZoom: _maxZoom,
                  backgroundColor: const Color(0xFFEDE6D8),
                  cameraConstraint: CameraConstraint.contain(bounds: _bounds),
                ),
                children: [
                  TileLayer(
                    key: ValueKey(_activeLayer),
                    tileProvider: tileProvider,
                    minZoom: _minZoom,
                    maxZoom: _maxZoom,
                    maxNativeZoom: 16,
                  ),
                  if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
                  if (markers.isNotEmpty) MarkerLayer(markers: markers),
                ],
              ),
              SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _focusTargets.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (context, idx) {
                            final (label, target, zoom) = _focusTargets[idx];
                            return ActionChip(
                              backgroundColor: AppColors.surfaceCard,
                              side: const BorderSide(
                                color: AppColors.surfaceStroke,
                              ),
                              label: Text(label),
                              onPressed: () =>
                                  _mapController.move(target, zoom),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final kind in MapLayerKind.values) ...[
                              ChoiceChip(
                                backgroundColor: AppColors.surfaceCard,
                                selectedColor: AppColors.brandTerracottaSoft,
                                label: Text(kind.label),
                                selected: _activeLayer == kind,
                                onSelected: (_) =>
                                    setState(() => _activeLayer = kind),
                              ),
                              const SizedBox(width: 6),
                            ],
                            FilterChip(
                              backgroundColor: AppColors.surfaceCard,
                              selectedColor: AppColors.brandOliveSoft,
                              label: const Text('Ruta coche'),
                              selected: _showCarRoute,
                              onSelected: (v) =>
                                  setState(() => _showCarRoute = v),
                            ),
                            const SizedBox(width: 6),
                            FilterChip(
                              backgroundColor: AppColors.surfaceCard,
                              selectedColor: AppColors.brandTerracottaSoft,
                              label: const Text('Sendero Vascos'),
                              selected: _showWalkRoute,
                              onSelected: (v) =>
                                  setState(() => _showWalkRoute = v),
                            ),
                            const SizedBox(width: 6),
                            FilterChip(
                              backgroundColor: AppColors.surfaceCard,
                              selectedColor: AppColors.brandGoldSoft,
                              label: const Text('Sitios'),
                              selected: _showSites,
                              onSelected: (v) => setState(() => _showSites = v),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 12,
                bottom: hasMiniPlayer ? 92 : 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (routes.isNotEmpty)
                      Row(
                        children: [
                          for (final r in routes)
                            Padding(
                              padding: const EdgeInsets.only(right: 6, bottom: 6),
                              child: ActionChip(
                                backgroundColor: AppColors.surfaceCard,
                                side: BorderSide(
                                  color: r.isWalk
                                      ? AppColors.brandTerracotta
                                      : AppColors.brandOlive,
                                ),
                                avatar: Icon(
                                  r.isWalk
                                      ? Icons.hiking_outlined
                                      : Icons.directions_car_outlined,
                                  size: 16,
                                  color: r.isWalk
                                      ? AppColors.brandTerracotta
                                      : AppColors.brandOlive,
                                ),
                                label: Text(
                                  '${r.distanceKm.toStringAsFixed(1)} km',
                                  style: AppTypography.tabularNumber.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                                onPressed: () => _showRouteSheet(r),
                              ),
                            ),
                        ],
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _activeLayer.attribution,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                bottom: hasMiniPlayer ? 92 : 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Material(
                      color: AppColors.surfaceCard,
                      elevation: 3,
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Aumentar zoom',
                            constraints: const BoxConstraints(
                              minWidth: AppConstants.minTouchTarget,
                              minHeight: AppConstants.minTouchTarget,
                            ),
                            color: AppColors.inkPrimary,
                            icon: const Icon(Icons.add_rounded),
                            onPressed: () => _changeZoom(1.0),
                          ),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.surfaceStroke,
                          ),
                          IconButton(
                            tooltip: 'Disminuir zoom',
                            constraints: const BoxConstraints(
                              minWidth: AppConstants.minTouchTarget,
                              minHeight: AppConstants.minTouchTarget,
                            ),
                            color: AppColors.inkPrimary,
                            icon: const Icon(Icons.remove_rounded),
                            onPressed: () => _changeZoom(-1.0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    FloatingActionButton(
                      heroTag: 'gps-fab',
                      backgroundColor: AppColors.surfaceCard,
                      foregroundColor: AppColors.brandOlive,
                      tooltip: 'Centrar en mi ubicación GPS',
                      onPressed: _centerOnUser,
                      child: _locating
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.2),
                            )
                          : const Icon(Icons.my_location_rounded),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SitePin extends StatelessWidget {
  const _SitePin({
    required this.site,
    required this.onTap,
  });

  final Site site;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (site.id) {
      'vascos' => AppColors.brandTerracotta,
      'dolmen-azutan' => AppColors.brandOlive,
      'pueblo-azutan' => const Color(0xFF2B6CB0),
      'centro-interpretacion' => const Color(0xFF6B46C1),
      'belvis-jara' => const Color(0xFF0F766E),
      _ => AppColors.brandGold,
    };
    final order = site.routeOrder;
    final label = order != null
        ? 'Parada $order: ${site.name}'
        : (site.coordinates.isApproximate
            ? '${site.name} (ubicación aproximada)'
            : site.name);

    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        label: label,
        button: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 2)),
                ],
              ),
              child: order != null
                  ? Text(
                      '$order',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  : const Icon(Icons.draw_rounded, size: 19, color: Colors.white),
            ),
            Container(
              width: 3,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
