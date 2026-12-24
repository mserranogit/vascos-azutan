import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/audio_track.dart';

class TracksRepository {
  const TracksRepository();

  Future<List<AudioTrack>> loadTracks() async {
    final raw = await rootBundle.loadString('assets/data/tracks.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AudioTrack.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}

final tracksRepositoryProvider = Provider<TracksRepository>((ref) {
  return const TracksRepository();
});

final tracksProvider = FutureProvider<List<AudioTrack>>((ref) async {
  return ref.watch(tracksRepositoryProvider).loadTracks();
});

final tracksForSiteProvider =
    Provider.family<List<AudioTrack>, String>((ref, siteId) {
  final tracks = ref.watch(tracksProvider).asData?.value ?? const [];
  return tracks.where((t) => t.siteId == siteId).toList(growable: false);
});
