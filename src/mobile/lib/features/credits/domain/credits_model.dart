import '../../../core/widgets/media_kind_badge.dart';

final class ImageCredit {
  const ImageCredit({
    required this.assetPath,
    required this.kind,
    required this.title,
    required this.author,
    required this.license,
    required this.sourceUrl,
  });

  final String assetPath;
  final MediaKind kind;
  final String title;
  final String author;
  final String license;
  final String sourceUrl;

  factory ImageCredit.fromJson(Map<String, dynamic> json) {
    final kindRaw = json['kind'] as String? ?? 'realPhoto';
    final kind = switch (kindRaw) {
      'aiRecreation' => MediaKind.aiRecreation,
      'diagram' => MediaKind.diagram,
      _ => MediaKind.realPhoto,
    };
    return ImageCredit(
      assetPath: json['assetPath'] as String? ?? '',
      kind: kind,
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      license: json['license'] as String? ?? '',
      sourceUrl: json['sourceUrl'] as String? ?? '',
    );
  }
}

final class CreditsData {
  const CreditsData({
    required this.notebookName,
    required this.notebookSourceCount,
    required this.notebookHighlights,
    required this.audioEngine,
    required this.audioVoices,
    required this.audioProcessing,
    required this.audioNote,
    required this.mapsTiles,
    required this.mapsRouting,
    required this.images,
  });

  final String notebookName;
  final int notebookSourceCount;
  final List<String> notebookHighlights;
  final String audioEngine;
  final List<String> audioVoices;
  final String audioProcessing;
  final String audioNote;
  final String mapsTiles;
  final String mapsRouting;
  final List<ImageCredit> images;

  ImageCredit? creditForAsset(String assetPath) {
    for (final img in images) {
      if (img.assetPath == assetPath) return img;
    }
    return null;
  }

  factory CreditsData.fromJson(Map<String, dynamic> json) {
    final nb = json['notebookSource'] as Map<String, dynamic>;
    final audio = json['audio'] as Map<String, dynamic>;
    final maps = json['maps'] as Map<String, dynamic>;
    return CreditsData(
      notebookName: nb['name'] as String? ?? '',
      notebookSourceCount: nb['sourceCount'] as int? ?? 0,
      notebookHighlights: (nb['highlights'] as List<dynamic>? ?? const [])
          .cast<String>(),
      audioEngine: audio['engine'] as String? ?? '',
      audioVoices: (audio['voices'] as List<dynamic>? ?? const []).cast<String>(),
      audioProcessing: audio['processing'] as String? ?? '',
      audioNote: audio['note'] as String? ?? '',
      mapsTiles: maps['tiles'] as String? ?? '',
      mapsRouting: maps['routing'] as String? ?? '',
      images: (json['images'] as List<dynamic>? ?? const [])
          .map((e) => ImageCredit.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
