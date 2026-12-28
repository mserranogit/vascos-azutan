import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_constants.dart';

enum MapLayerKind {
  streets(
    label: 'Calles',
    assetPath: AppConstants.mbtilesStreetsAssetPath,
    localFileName: 'toledo_jara_streets_v3.mbtiles',
    attribution: '© Esri, HERE, Garmin, © OpenStreetMap (offline)',
  ),
  topo(
    label: 'Topográfico',
    assetPath: AppConstants.mbtilesTopoAssetPath,
    localFileName: 'toledo_jara_topo_v3.mbtiles',
    attribution: '© OpenStreetMap · OpenTopoMap (offline)',
  ),
  satellite(
    label: 'Satélite',
    assetPath: AppConstants.mbtilesSatelliteAssetPath,
    localFileName: 'toledo_jara_satellite_v3.mbtiles',
    attribution: '© Esri, Maxar, Earthstar (offline)',
  );

  const MapLayerKind({
    required this.label,
    required this.assetPath,
    required this.localFileName,
    required this.attribution,
  });

  final String label;
  final String assetPath;
  final String localFileName;
  final String attribution;
}

/// Copia los MBTiles de las 3 capas offline desde assets al almacenamiento interno
/// una sola vez para lectura SQLite rápida y 100 % sin conexión.
class MapAssetInstaller {
  const MapAssetInstaller();

  Future<Map<MapLayerKind, String>> ensureAllInstalled() async {
    final supportDir = await getApplicationSupportDirectory();
    await supportDir.create(recursive: true);

    final out = <MapLayerKind, String>{};
    for (final kind in MapLayerKind.values) {
      final target = File(p.join(supportDir.path, kind.localFileName));
      final data = await rootBundle.load(kind.assetPath);
      final expectedLen = data.lengthInBytes;

      if (!await target.exists() || await target.length() != expectedLen) {
        final bytes = data.buffer.asUint8List(data.offsetInBytes, expectedLen);
        await target.writeAsBytes(bytes, flush: true);
      }
      out[kind] = target.path;
    }
    return out;
  }
}

final mapAssetInstallerProvider = Provider<MapAssetInstaller>((ref) {
  return const MapAssetInstaller();
});

final mbtilesPathsProvider = FutureProvider<Map<MapLayerKind, String>>((ref) {
  return ref.watch(mapAssetInstallerProvider).ensureAllInstalled();
});
