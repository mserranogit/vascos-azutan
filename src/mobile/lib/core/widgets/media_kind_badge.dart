import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum MediaKind {
  realPhoto,
  aiRecreation,
  diagram,
}

/// Etiqueta obligatoria sobre cada imagen o portada para distinguir
/// fotografías reales de recreaciones históricas generadas con IA.
class MediaKindBadge extends StatelessWidget {
  const MediaKindBadge({
    required this.kind,
    super.key,
  });

  final MediaKind kind;

  @override
  Widget build(BuildContext context) {
    final (label, icon, bgColor) = switch (kind) {
      MediaKind.realPhoto => (
          'Foto real',
          Icons.photo_camera_outlined,
          AppColors.badgeRealPhoto,
        ),
      MediaKind.aiRecreation => (
          'Recreación IA',
          Icons.auto_awesome_outlined,
          AppColors.badgeAiRecreation,
        ),
      MediaKind.diagram => (
          'Esquema',
          Icons.map_outlined,
          AppColors.badgeDiagram,
        ),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.inkOnBrand),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.inkOnBrand,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
