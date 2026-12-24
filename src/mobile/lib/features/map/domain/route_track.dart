import 'dart:convert';

import 'package:latlong2/latlong.dart';

final class RouteTrack {
  const RouteTrack({
    required this.id,
    required this.name,
    required this.mode,
    required this.distanceKm,
    required this.durationHint,
    required this.surfaceWarning,
    required this.isSchematic,
    required this.points,
  });

  final String id;
  final String name;
  final String mode; // car | walk
  final double distanceKm;
  final String durationHint;
  final String surfaceWarning;
  final bool isSchematic;
  final List<LatLng> points;

  bool get isWalk => mode == 'walk';

  /// Parser puro para FeatureCollection GeoJSON (LineString / MultiLineString).
  static List<RouteTrack> parseGeoJsonCollection(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final features = decoded['features'] as List<dynamic>? ?? const [];
    final results = <RouteTrack>[];

    for (final f in features) {
      final feature = f as Map<String, dynamic>;
      final props = feature['properties'] as Map<String, dynamic>? ?? const {};
      final geometry = feature['geometry'] as Map<String, dynamic>? ?? const {};
      final type = geometry['type'] as String? ?? '';
      final coords = geometry['coordinates'] as List<dynamic>? ?? const [];

      final points = <LatLng>[];
      if (type == 'LineString') {
        for (final pt in coords) {
          final pair = pt as List<dynamic>;
          if (pair.length >= 2) {
            points.add(LatLng(
              (pair[1] as num).toDouble(),
              (pair[0] as num).toDouble(),
            ));
          }
        }
      } else if (type == 'MultiLineString') {
        for (final line in coords) {
          for (final pt in (line as List<dynamic>)) {
            final pair = pt as List<dynamic>;
            if (pair.length >= 2) {
              points.add(LatLng(
                (pair[1] as num).toDouble(),
                (pair[0] as num).toDouble(),
              ));
            }
          }
        }
      }

      if (points.isEmpty) continue;
      results.add(
        RouteTrack(
          id: props['id'] as String? ?? 'route-${results.length}',
          name: props['name'] as String? ?? 'Ruta',
          mode: props['mode'] as String? ?? 'car',
          distanceKm: (props['distanceKm'] as num?)?.toDouble() ?? 0,
          durationHint: props['durationHint'] as String? ?? '',
          surfaceWarning: props['surfaceWarning'] as String? ?? '',
          isSchematic: props['isSchematic'] as bool? ?? false,
          points: points,
        ),
      );
    }
    return results;
  }
}
