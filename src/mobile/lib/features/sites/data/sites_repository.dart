import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/site_models.dart';

class SitesRepository {
  const SitesRepository();

  Future<List<Site>> loadSites() async {
    final raw = await rootBundle.loadString('assets/data/sites.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Site.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}

final sitesRepositoryProvider = Provider<SitesRepository>((ref) {
  return const SitesRepository();
});

final sitesProvider = FutureProvider<List<Site>>((ref) async {
  return ref.watch(sitesRepositoryProvider).loadSites();
});

final siteByIdProvider = Provider.family<Site?, String>((ref, siteId) {
  final sites = ref.watch(sitesProvider).asData?.value;
  if (sites == null) return null;
  for (final s in sites) {
    if (s.id == siteId) return s;
  }
  return null;
});
