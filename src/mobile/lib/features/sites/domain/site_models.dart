import '../../../core/widgets/media_kind_badge.dart';

final class SiteCoordinates {
  const SiteCoordinates({
    required this.lat,
    required this.lng,
    required this.isApproximate,
    required this.label,
    required this.utmLabel,
  });

  final double lat;
  final double lng;
  final bool isApproximate;
  final String label;
  final String utmLabel;

  factory SiteCoordinates.fromJson(Map<String, dynamic> json) {
    return SiteCoordinates(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      isApproximate: json['isApproximate'] as bool? ?? false,
      label: json['label'] as String? ?? '',
      utmLabel: json['utmLabel'] as String? ?? '',
    );
  }
}

final class SiteVisitInfo {
  const SiteVisitInfo({
    required this.schedule,
    required this.price,
    required this.access,
    required this.contact,
    required this.warning,
    required this.interpretationCenter,
  });

  final String schedule;
  final String price;
  final String access;
  final String contact;
  final String warning;
  final String interpretationCenter;

  factory SiteVisitInfo.fromJson(Map<String, dynamic> json) {
    return SiteVisitInfo(
      schedule: json['schedule'] as String? ?? '',
      price: json['price'] as String? ?? '',
      access: json['access'] as String? ?? '',
      contact: json['contact'] as String? ?? '',
      warning: json['warning'] as String? ?? '',
      interpretationCenter: json['interpretationCenter'] as String? ?? '',
    );
  }
}

final class SiteSection {
  const SiteSection({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  factory SiteSection.fromJson(Map<String, dynamic> json) {
    return SiteSection(
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }
}

final class SiteImage {
  const SiteImage({
    required this.id,
    required this.assetPath,
    required this.caption,
    required this.kind,
  });

  final String id;
  final String assetPath;
  final String caption;
  final MediaKind kind;

  factory SiteImage.fromJson(Map<String, dynamic> json) {
    final kindRaw = json['kind'] as String? ?? 'realPhoto';
    final kind = switch (kindRaw) {
      'aiRecreation' => MediaKind.aiRecreation,
      'diagram' => MediaKind.diagram,
      _ => MediaKind.realPhoto,
    };
    return SiteImage(
      id: json['id'] as String? ?? '',
      assetPath: json['assetPath'] as String? ?? '',
      caption: json['caption'] as String? ?? '',
      kind: kind,
    );
  }
}

final class Site {
  const Site({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    this.routeOrder,
    required this.municipality,
    required this.place,
    required this.coordinates,
    required this.chronologyLabel,
    required this.bicStatus,
    required this.areaSummary,
    required this.visitInfo,
    required this.conservationNote,
    required this.discrepancies,
    required this.summary,
    required this.sections,
    required this.images,
    required this.trackIds,
    required this.sources,
  });

  final String id;
  final String name;
  final String subtitle;
  final String category; // primary | extra
  final int? routeOrder; // 1..5 si forma parte de la ruta principal
  final String municipality;
  final String place;
  final SiteCoordinates coordinates;
  final String chronologyLabel;
  final String bicStatus;
  final String areaSummary;
  final SiteVisitInfo visitInfo;
  final String conservationNote;
  final List<String> discrepancies;
  final String summary;
  final List<SiteSection> sections;
  final List<SiteImage> images;
  final List<String> trackIds;
  final List<String> sources;

  bool get isPrimary => category == 'primary';

  /// Imagen principal sugerida para cabeceras y tarjetas (prioriza foto real si existe).
  SiteImage get heroImage => images.firstWhere(
        (img) => img.kind == MediaKind.realPhoto && !img.assetPath.contains('vascos_muralla'),
        orElse: () => images.first,
      );

  factory Site.fromJson(Map<String, dynamic> json) {
    return Site(
      id: json['id'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      category: json['category'] as String? ?? 'extra',
      routeOrder: (json['routeOrder'] as num?)?.toInt(),
      municipality: json['municipality'] as String? ?? '',
      place: json['place'] as String? ?? '',
      coordinates: SiteCoordinates.fromJson(
        json['coordinates'] as Map<String, dynamic>,
      ),
      chronologyLabel: json['chronologyLabel'] as String? ?? '',
      bicStatus: json['bicStatus'] as String? ?? '',
      areaSummary: json['areaSummary'] as String? ?? '',
      visitInfo: SiteVisitInfo.fromJson(
        json['visitInfo'] as Map<String, dynamic>,
      ),
      conservationNote: json['conservationNote'] as String? ?? '',
      discrepancies: (json['discrepancies'] as List<dynamic>? ?? const [])
          .cast<String>(),
      summary: json['summary'] as String? ?? '',
      sections: (json['sections'] as List<dynamic>? ?? const [])
          .map((e) => SiteSection.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      images: (json['images'] as List<dynamic>? ?? const [])
          .map((e) => SiteImage.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      trackIds: (json['trackIds'] as List<dynamic>? ?? const [])
          .cast<String>(),
      sources: (json['sources'] as List<dynamic>? ?? const []).cast<String>(),
    );
  }
}
