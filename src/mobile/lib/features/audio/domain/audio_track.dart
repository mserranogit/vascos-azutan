final class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.siteId,
    required this.order,
    required this.title,
    required this.durationSeconds,
    required this.assetPath,
    required this.coverImagePath,
    required this.coverIsRecreation,
    required this.voice,
    required this.summary,
    required this.transcript,
    required this.sourceRefs,
  });

  final String id;
  final String siteId;
  final int order;
  final String title;
  final int durationSeconds;
  final String assetPath;
  final String coverImagePath;
  final bool coverIsRecreation;
  final String voice;
  final String summary;
  final String transcript;
  final List<String> sourceRefs;

  String get formattedDuration {
    final m = durationSeconds ~/ 60;
    final s = (durationSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  factory AudioTrack.fromJson(Map<String, dynamic> json) {
    return AudioTrack(
      id: json['id'] as String,
      siteId: json['siteId'] as String,
      order: json['order'] as int? ?? 0,
      title: json['title'] as String,
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      assetPath: json['assetPath'] as String,
      coverImagePath: json['coverImagePath'] as String? ?? '',
      coverIsRecreation: json['coverIsRecreation'] as bool? ?? false,
      voice: json['voice'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      transcript: json['transcript'] as String? ?? '',
      sourceRefs: (json['sourceRefs'] as List<dynamic>? ?? const [])
          .cast<String>(),
    );
  }
}
