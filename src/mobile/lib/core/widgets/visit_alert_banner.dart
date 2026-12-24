import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Aviso de alta visibilidad para condiciones de acceso o conservación.
class VisitAlertBanner extends StatelessWidget {
  const VisitAlertBanner({
    required this.title,
    required this.message,
    this.icon = Icons.info_outline,
    this.isWarning = true,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final bg = isWarning ? AppColors.statusAlertSoft : AppColors.brandOliveSoft;
    final accent = isWarning ? AppColors.statusAlert : AppColors.brandOlive;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(width: AppConstants.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(color: accent),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
