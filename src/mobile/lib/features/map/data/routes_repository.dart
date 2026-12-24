import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/route_track.dart';

class RoutesRepository {
  const RoutesRepository();

  static const _files = [
    'assets/data/routes/azutan_dolmen_vascos.geojson',
    'assets/data/routes/vascos_interior.geojson',
  ];

  Future<List<RouteTrack>> loadAllRoutes() async {
    final all = <RouteTrack>[];
    for (final path in _files) {
      final raw = await rootBundle.loadString(path);
      all.addAll(RouteTrack.parseGeoJsonCollection(raw));
    }
    return all;
  }
}

final routesRepositoryProvider = Provider<RoutesRepository>((ref) {
  return const RoutesRepository();
});

final routesProvider = FutureProvider<List<RouteTrack>>((ref) async {
  return ref.watch(routesRepositoryProvider).loadAllRoutes();
});
