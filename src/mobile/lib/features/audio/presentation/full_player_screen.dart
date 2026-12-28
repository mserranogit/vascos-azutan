import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/media_kind_badge.dart';
import '../../../core/widgets/visit_alert_banner.dart';
import '../data/audio_controller.dart';
import '../data/tracks_repository.dart';
import '../domain/audio_playback_state.dart';

class FullPlayerScreen extends ConsumerStatefulWidget {
  const FullPlayerScreen({
    required this.trackId,
    super.key,
  });

  final String trackId;

  @override
  ConsumerState<FullPlayerScreen> createState() => _FullPlayerScreenState();
}

class _FullPlayerScreenState extends ConsumerState<FullPlayerScreen> {
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tracksAsync = ref.watch(tracksProvider);
    final audioState = ref.watch(audioControllerProvider);
    final controller = ref.read(audioControllerProvider.notifier);

    return tracksAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error al cargar audio: $e')),
      ),
      data: (allTracks) {
        if (!_initialized) {
          _initialized = true;
          final currentId = audioState.currentTrack?.id;
          if (currentId != widget.trackId) {
            final target =
                allTracks.where((t) => t.id == widget.trackId).firstOrNull;
            if (target != null) {
              final siteQueue = allTracks
                  .where((t) => t.siteId == target.siteId)
                  .toList(growable: false);
              final startIdx =
                  siteQueue.indexWhere((t) => t.id == widget.trackId);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  controller.playQueue(siteQueue, startIndex: startIdx);
                }
              });
            }
          }
        }

        final track = audioState.currentTrack ??
            allTracks.where((t) => t.id == widget.trackId).firstOrNull;
        if (track == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Pista no encontrada.')),
          );
        }

        final effectiveDuration = audioState.duration.inSeconds > 0
            ? audioState.duration
            : Duration(seconds: track.durationSeconds);
        final sliderMax = effectiveDuration.inMilliseconds.toDouble().clamp(1.0, double.infinity);
        final sliderValue =
            audioState.position.inMilliseconds.toDouble().clamp(0.0, sliderMax);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              _siteDisplayName(track.siteId),
              style: textTheme.titleMedium,
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spaceXl,
              AppConstants.spaceSm,
              AppConstants.spaceXl,
              AppConstants.space3xl,
            ),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        track.coverImagePath,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: AppConstants.spaceMd,
                        left: AppConstants.spaceMd,
                        child: MediaKindBadge(
                          kind: track.coverIsRecreation
                              ? MediaKind.aiRecreation
                              : MediaKind.realPhoto,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceXl),
              Text(
                'Pista ${track.order} · ${track.voice.contains('Elvira') ? 'Narración Elvira' : 'Narración Álvaro'}',
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.brandTerracotta,
                ),
              ),
              const SizedBox(height: 4),
              Text(track.title, style: textTheme.headlineMedium),
              const SizedBox(height: AppConstants.spaceXs),
              Text(track.summary, style: textTheme.bodyMedium),
              if (audioState.errorMessage != null) ...[
                const SizedBox(height: AppConstants.spaceMd),
                VisitAlertBanner(
                  title: 'Aviso de reproducción',
                  message: audioState.errorMessage!,
                ),
              ],
              const SizedBox(height: AppConstants.spaceLg),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.brandTerracotta,
                  inactiveTrackColor: AppColors.surfaceMuted,
                  thumbColor: AppColors.brandTerracotta,
                  trackHeight: 4,
                ),
                child: Slider(
                  value: sliderValue,
                  max: sliderMax,
                  onChanged: (val) =>
                      controller.seekTo(Duration(milliseconds: val.round())),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AudioPlaybackState.formatDuration(audioState.position),
                    style: AppTypography.tabularNumber.copyWith(
                      fontSize: 13,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  Text(
                    AudioPlaybackState.formatDuration(effectiveDuration),
                    style: AppTypography.tabularNumber.copyWith(
                      fontSize: 13,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'Pista anterior',
                    iconSize: 32,
                    onPressed: controller.skipPrevious,
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(52, 48),
                      foregroundColor: AppColors.inkPrimary,
                    ),
                    onPressed: () => controller.skipBySeconds(-15),
                    child: const Text('-15 s', style: AppTypography.tabularNumber),
                  ),
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: controller.togglePlayPause,
                      child: audioState.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.inkOnBrand,
                              ),
                            )
                          : Icon(
                              audioState.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 36,
                            ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(52, 48),
                      foregroundColor: AppColors.inkPrimary,
                    ),
                    onPressed: () => controller.skipBySeconds(15),
                    child: const Text('+15 s', style: AppTypography.tabularNumber),
                  ),
                  IconButton(
                    tooltip: 'Pista siguiente',
                    iconSize: 32,
                    onPressed:
                        audioState.hasNext ? controller.skipNext : null,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceLg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd,
                    vertical: AppConstants.spaceSm,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('Velocidad', style: textTheme.labelLarge),
                          const Spacer(),
                          for (final speed in kSupportedPlaybackSpeeds) ...[
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: ChoiceChip(
                                label: Text('${speed}x'),
                                selected: audioState.speed == speed,
                                onSelected: (_) => controller.setSpeed(speed),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const Divider(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Reproducción secuencial automática',
                          style: textTheme.titleSmall,
                        ),
                        value: audioState.autoAdvance,
                        onChanged: (_) => controller.toggleAutoAdvance(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.space2xl),
              Row(
                children: [
                  Expanded(
                    child: Text('Transcripción', style: textTheme.titleLarge),
                  ),
                  IconButton(
                    tooltip: 'Reducir letra',
                    onPressed: () => controller.changeTranscriptScale(-0.1),
                    icon: const Icon(Icons.text_decrease_rounded),
                  ),
                  IconButton(
                    tooltip: 'Aumentar letra',
                    onPressed: () => controller.changeTranscriptScale(0.1),
                    icon: const Icon(Icons.text_increase_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spaceLg),
                  child: Text(
                    track.transcript,
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 15 * audioState.transcriptFontScale,
                      height: 1.65,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              Text(
                'Fuentes de esta pista: ${track.sourceRefs.join(' · ')}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }

  static String _siteDisplayName(String siteId) => switch (siteId) {
        'vascos' => 'Ciudad de Vascos',
        'dolmen-azutan' => 'Dolmen de Azután',
        'pueblo-azutan' => 'Pueblo de Azután',
        'belvis-jara' => 'Belvís de la Jara',
        'sevilleja-idolo' => 'Ídolo de Sevilleja',
        _ => 'Audioguía',
      };
}
