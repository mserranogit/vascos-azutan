import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:piedras_de_toledo/features/map/domain/route_track.dart';

void main() {
  test('parses real OSRM car route and schematic Vascos walk route', () {
    final carRaw = File('assets/data/routes/azutan_dolmen_vascos.geojson')
        .readAsStringSync();
    final walkRaw =
        File('assets/data/routes/vascos_interior.geojson').readAsStringSync();

    final carRoutes = RouteTrack.parseGeoJsonCollection(carRaw);
    final walkRoutes = RouteTrack.parseGeoJsonCollection(walkRaw);

    expect(carRoutes, hasLength(1));
    expect(carRoutes.first.isWalk, isFalse);
    expect(carRoutes.first.distanceKm, greaterThan(30));
    expect(carRoutes.first.points.length, greaterThan(100));

    expect(walkRoutes, hasLength(1));
    expect(walkRoutes.first.isWalk, isTrue);
    expect(walkRoutes.first.isSchematic, isTrue);
    expect(walkRoutes.first.points.length, 6);
  });
}
