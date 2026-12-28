import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:piedras_de_toledo/features/timeline/domain/timeline_event.dart';

void main() {
  test('timeline sorts chronologically (BCE to CE) and filters by site', () {
    final raw = File('assets/data/timeline.json').readAsStringSync();
    final events = (jsonDecode(raw) as List<dynamic>)
        .map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);

    final sorted = filterAndSortTimeline(events, siteFilter: 'all');
    expect(sorted.length, 17);
    expect(sorted.first.yearSort, lessThan(sorted.last.yearSort));
    expect(sorted.first.dateLabel, 'Pleistoceno Medio');
    expect(sorted.last.dateLabel, '12 de agosto de 2008');

    final belvisOnly = filterAndSortTimeline(events, siteFilter: 'belvis-jara');
    expect(belvisOnly.length, 2);
    expect(belvisOnly.every((e) => e.siteId == 'belvis-jara'), isTrue);

    final vascosOnly = filterAndSortTimeline(events, siteFilter: 'vascos');
    expect(vascosOnly, isNotEmpty);
    expect(vascosOnly.every((e) => e.siteId == 'vascos'), isTrue);

    final dolmenOnly =
        filterAndSortTimeline(events, siteFilter: 'dolmen-azutan');
    expect(dolmenOnly, isNotEmpty);
    expect(dolmenOnly.every((e) => e.siteId == 'dolmen-azutan'), isTrue);
  });
}
