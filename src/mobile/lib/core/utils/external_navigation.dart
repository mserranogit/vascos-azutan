import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/sites/domain/site_models.dart';

/// Abre directamente la navegación gratuita paso a paso en la app nativa de
/// Google Maps (sin API key ni facturación), con fallbacks progresivos.
Future<void> openGoogleMapsDirections(
  BuildContext context,
  Site site,
) async {
  final lat = site.coordinates.lat;
  final lng = site.coordinates.lng;
  final encodedName = Uri.encodeComponent(site.name);

  final candidates = <Uri>[
    // 1. Intent nativo directo de navegación en Google Maps Android (gratis).
    Uri.parse('google.navigation:q=$lat,$lng&mode=d'),
    // 2. URL universal de indicaciones de Google Maps (abre la app si está instalada).
    Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    ),
    // 3. Intent genérico geo: (Waze, OsmAnd, Organic Maps, etc.).
    Uri.parse('geo:$lat,$lng?q=$lat,$lng($encodedName)'),
  ];

  for (final uri in candidates) {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    } catch (_) {
      // Probamos el siguiente fallback.
    }
  }

  final coords = '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
  await Clipboard.setData(ClipboardData(text: coords));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'No se pudo abrir Google Maps. Coordenadas copiadas: $coords',
        ),
      ),
    );
  }
}
