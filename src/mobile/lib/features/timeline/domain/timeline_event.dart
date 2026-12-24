final class TimelineEvent {
  const TimelineEvent({
    required this.id,
    required this.yearSort,
    required this.dateLabel,
    required this.periodLabel,
    required this.title,
    required this.description,
    required this.siteId,
    required this.relatedTrackId,
    required this.sourceRef,
  });

  final String id;
  final int yearSort;
  final String dateLabel;
  final String periodLabel;
  final String title;
  final String description;
  final String siteId;
  final String relatedTrackId;
  final String sourceRef;

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      id: json['id'] as String,
      yearSort: json['yearSort'] as int? ?? 0,
      dateLabel: json['dateLabel'] as String? ?? '',
      periodLabel: json['periodLabel'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      siteId: json['siteId'] as String? ?? 'vascos',
      relatedTrackId: json['relatedTrackId'] as String? ?? '',
      sourceRef: json['sourceRef'] as String? ?? '',
    );
  }
}

List<TimelineEvent> filterAndSortTimeline(
  List<TimelineEvent> events, {
  required String siteFilter,
}) {
  final filtered = siteFilter == 'all'
      ? List<TimelineEvent>.from(events)
      : events.where((e) => e.siteId == siteFilter).toList();
  filtered.sort((a, b) => a.yearSort.compareTo(b.yearSort));
  return filtered;
}
