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

    expect(sites.length, 4);
    expect(sites.where((s) => s.isPrimary).length, 2);
    expect(tracks.length, 18);
    expect(credits.images.length, 11);

    final sevilleja = sites.firstWhere((s) => s.id == 'sevilleja-idolo');
    expect(sevilleja.coordinates.isApproximate, isTrue);

    final vascos = sites.firstWhere((s) => s.id == 'vascos');
    expect(vascos.trackIds.length, 9);
    expect(vascos.discrepancies, isNotEmpty);
  });
}
