import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/audio_controller.dart';

/// Mini-reproductor flotante persistente encima de la NavigationBar.
/// Solo se muestra cuando hay una pista activa en cola.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioControllerProvider);
    final track = audioState.currentTrack;
    if (track == null) return const SizedBox.shrink();

    final controller = ref.read(audioControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spaceMd,
        0,
        AppConstants.spaceMd,
        AppConstants.spaceSm,
      ),
      child: Material(
        color: AppColors.inkPrimary,
        elevation: 6,
        shadowColor: AppColors.inkPrimary.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(AppConstants.radiusMiniPlayer),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/player/${track.id}'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        track.coverImagePath,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.title,
                            style: textTheme.titleSmall?.copyWith(
                              color: AppColors.inkOnBrand,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${_shortSiteName(track.siteId)} · ${track.formattedDuration}',
                            style: AppTypography.tabularNumber.copyWith(
                              fontSize: 12,
                              color: const Color(0xFFD6CBB7),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: audioState.isPlaying ? 'Pausar' : 'Reproducir',
                      color: AppColors.inkOnBrand,
                      iconSize: 28,
                      onPressed: controller.togglePlayPause,
                      icon: Icon(
                        audioState.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar reproductor',
                      color: const Color(0xFFC9BEA9),
                      iconSize: 20,
                      onPressed: controller.stopAndClose,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              LinearProgressIndicator(
                value: audioState.progress,
                minHeight: 3,
                backgroundColor: const Color(0xFF3C342B),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.brandGold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _shortSiteName(String siteId) => switch (siteId) {
        'vascos' => 'Vascos',
        'dolmen-azutan' => 'Dolmen de Azután',
        'pueblo-azutan' => 'Azután',
        'belvis-jara' => 'Belvís',
        'sevilleja-idolo' => 'Sevilleja',
        _ => '',
      };
}
