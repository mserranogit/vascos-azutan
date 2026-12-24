import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/timeline_event.dart';

class TimelineRepository {
  const TimelineRepository();

  Future<List<TimelineEvent>> loadEvents() async {
    final raw = await rootBundle.loadString('assets/data/timeline.json');
    final list = jsonDecode(raw) as List<dynamic>;
    final events = list
        .map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return filterAndSortTimeline(events, siteFilter: 'all');
  }
}

final timelineRepositoryProvider = Provider<TimelineRepository>((ref) {
  return const TimelineRepository();
});

final timelineEventsProvider = FutureProvider<List<TimelineEvent>>((ref) async {
  return ref.watch(timelineRepositoryProvider).loadEvents();
});
