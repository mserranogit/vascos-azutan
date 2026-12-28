import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piedras_de_toledo/features/audio/data/tracks_repository.dart';
import 'package:piedras_de_toledo/features/credits/data/credits_repository.dart';
import 'package:piedras_de_toledo/features/sites/data/sites_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads real sites, tracks, and credits JSON assets cleanly', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final sites = await container.read(sitesProvider.future);
    final tracks = await container.read(tracksProvider.future);
    final credits = await container.read(creditsProvider.future);

    expect(sites.length, 6);
    expect(sites.where((s) => s.isPrimary).length, 2);
    expect(sites.where((s) => s.routeOrder != null).length, 5);
    expect(tracks.length, 20);
    expect(credits.images.length, 16);

    final belvis = sites.firstWhere((s) => s.id == 'belvis-jara');
    expect(belvis.trackIds, ['b01', 'b02']);
    final puebloAzutan = sites.firstWhere((s) => s.id == 'pueblo-azutan');
    expect(puebloAzutan.trackIds, ['p01', 'p02']);

    final routeIds = sites
        .where((s) => s.routeOrder != null)
        .toList()
      ..sort((a, b) => a.routeOrder!.compareTo(b.routeOrder!));
    expect(
      routeIds.map((s) => s.id).toList(),
      [
        'pueblo-azutan',
        'dolmen-azutan',
        'centro-interpretacion',
        'vascos',
        'belvis-jara',
      ],
    );

    final sevilleja = sites.firstWhere((s) => s.id == 'sevilleja-idolo');
    expect(sevilleja.coordinates.isApproximate, isTrue);

    final vascos = sites.firstWhere((s) => s.id == 'vascos');
    expect(vascos.trackIds.length, 9);
    expect(vascos.discrepancies, isNotEmpty);
  });
}
