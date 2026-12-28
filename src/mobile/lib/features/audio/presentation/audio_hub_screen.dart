import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/section_header.dart';
import '../data/audio_controller.dart';
import '../data/tracks_repository.dart';
import '../domain/audio_track.dart';

class AudioHubScreen extends ConsumerStatefulWidget {
  const AudioHubScreen({super.key});

  @override
  ConsumerState<AudioHubScreen> createState() => _AudioHubScreenState();
}

class _AudioHubScreenState extends ConsumerState<AudioHubScreen> {
  String _selectedSiteId = 'all';

  static const _filters = [
    ('all', 'Todos'),
    ('pueblo-azutan', 'Azután'),
    ('dolmen-azutan', 'Dolmen'),
    ('vascos', 'Vascos'),
    ('belvis-jara', 'Belvís'),
    ('sevilleja-idolo', 'Sevilleja'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tracksAsync = ref.watch(tracksProvider);
    final audioState = ref.watch(audioControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Audioguía')),
      body: tracksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error al cargar pistas: $e')),
        data: (allTracks) {
          final visible = _selectedSiteId == 'all'
              ? allTracks
              : allTracks
                  .where((t) => t.siteId == _selectedSiteId)
                  .toList(growable: false);
          final totalSec =
              visible.fold<int>(0, (acc, t) => acc + t.durationSeconds);
          final bottomPad = audioState.hasActiveTrack ? 96.0 : 24.0;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppConstants.spaceXl,
              AppConstants.spaceSm,
              AppConstants.spaceXl,
              bottomPad,
            ),
            children: [
              SectionHeader(
                title: '${visible.length} píldoras cortas',
                subtitle:
                    '${totalSec ~/ 60}:${(totalSec % 60).toString().padLeft(2, '0')} min · Escucha en segundo plano + transcripción.',
                trailing: FilledButton.icon(
                  onPressed: visible.isEmpty
                      ? null
                      : () async {
                          await ref
                              .read(audioControllerProvider.notifier)
                              .playQueue(visible, startIndex: 0);
                          if (context.mounted) {
                            context.push('/player/${visible.first.id}');
                          }
                        },
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Reproducir'),
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppConstants.spaceSm),
                  itemBuilder: (context, idx) {
                    final (id, label) = _filters[idx];
                    final selected = _selectedSiteId == id;
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedSiteId = id),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              for (int i = 0; i < visible.length; i++) ...[
                _TrackListTile(
                  track: visible[i],
                  isActive: audioState.currentTrack?.id == visible[i].id,
                  isPlaying: audioState.isPlaying &&
                      audioState.currentTrack?.id == visible[i].id,
                  onTap: () async {
                    await ref
                        .read(audioControllerProvider.notifier)
                        .playQueue(visible, startIndex: i);
                    if (context.mounted) {
                      context.push('/player/${visible[i].id}');
                    }
                  },
                ),
                const SizedBox(height: AppConstants.spaceSm),
              ],
              if (visible.isEmpty)
                Text(
                  'No hay pistas para este filtro.',
                  style: textTheme.bodyMedium,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TrackListTile extends StatelessWidget {
  const _TrackListTile({
    required this.track,
    required this.isActive,
    required this.isPlaying,
    required this.onTap,
  });

  final AudioTrack track;
  final bool isActive;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = switch (track.siteId) {
      'vascos' => AppColors.brandTerracotta,
      'dolmen-azutan' => AppColors.brandOlive,
      'pueblo-azutan' => const Color(0xFF2B6CB0),
      'belvis-jara' => const Color(0xFF0F766E),
      _ => AppColors.brandGold,
    };

    return Card(
      color: isActive ? AppColors.brandTerracottaSoft : AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        side: BorderSide(
          color: isActive ? AppColors.brandTerracotta : AppColors.surfaceStroke,
        ),
      ),
      child: ListTile(
        minVerticalPadding: 12,
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.14),
          foregroundColor: accent,
          child: isPlaying
              ? const Icon(Icons.graphic_eq_rounded, size: 20)
              : Text('${track.order}', style: AppTypography.tabularNumber),
        ),
        title: Text(track.title, style: textTheme.titleSmall),
        subtitle: Text(
          '${track.formattedDuration} · ${track.summary}',
          style: textTheme.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(
          isPlaying
              ? Icons.pause_circle_filled_rounded
              : Icons.play_circle_fill_rounded,
          color: accent,
          size: 32,
        ),
        onTap: onTap,
      ),
    );
  }
}
