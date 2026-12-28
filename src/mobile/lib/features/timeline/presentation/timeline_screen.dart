import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_header.dart';
import '../../audio/data/audio_controller.dart';
import '../data/timeline_repository.dart';
import '../domain/timeline_event.dart';

class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({super.key});

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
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
    final eventsAsync = ref.watch(timelineEventsProvider);
    final hasMiniPlayer = ref.watch(audioControllerProvider).hasActiveTrack;

    return Scaffold(
      appBar: AppBar(title: const Text('Línea temporal')),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error al cargar cronología: $e')),
        data: (events) {
          final visible = filterAndSortTimeline(
            events,
            siteFilter: _selectedSiteId,
          );

          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppConstants.spaceXl,
              AppConstants.spaceSm,
              AppConstants.spaceXl,
              hasMiniPlayer ? 96.0 : 32.0,
            ),
            children: [
              SectionHeader(
                title: 'De la Prehistoria a hoy',
                subtitle: visible.length == 1
                    ? '1 hito en el periodo seleccionado.'
                    : '${visible.length} hitos ordenados cronológicamente.',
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
                    return ChoiceChip(
                      label: Text(label),
                      selected: _selectedSiteId == id,
                      onSelected: (_) => setState(() => _selectedSiteId = id),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              for (int i = 0; i < visible.length; i++)
                _TimelineRow(
                  event: visible[i],
                  isLast: i == visible.length - 1,
                ),
              if (visible.isEmpty)
                Text(
                  'Sin hitos para el filtro seleccionado.',
                  style: textTheme.bodyMedium,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.event,
    required this.isLast,
  });

  final TimelineEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (siteLabel, accent) = switch (event.siteId) {
      'vascos' => ('Ciudad de Vascos', AppColors.brandTerracotta),
      'dolmen-azutan' => ('Dolmen de Azután', AppColors.brandOlive),
      'pueblo-azutan' => ('Pueblo de Azután', const Color(0xFF2B6CB0)),
      'centro-interpretacion' => ('Centro de Interpretación', const Color(0xFF6B46C1)),
      'belvis-jara' => ('Belvís de la Jara', const Color(0xFF0F766E)),
      'sevilleja-idolo' => ('Sevilleja de la Jara', AppColors.brandGold),
      _ => ('La Jara', AppColors.brandGold),
    };

    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 11,
            top: 26,
            bottom: 0,
            child: Container(
              width: 2,
              color: AppColors.surfaceStroke,
            ),
          ),
        Positioned(
          left: 5,
          top: 20,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.surfaceCanvas,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.35),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            left: 30,
            bottom: AppConstants.spaceMd,
          ),
          child: Card(
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spaceLg,
                vertical: 6,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(
                AppConstants.spaceLg,
                0,
                AppConstants.spaceLg,
                AppConstants.spaceLg,
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: event.dateLabel,
                          style: textTheme.labelMedium?.copyWith(color: accent),
                        ),
                        TextSpan(
                          text: ' · ${event.periodLabel}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(event.title, style: textTheme.titleMedium),
                ],
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(event.description, style: textTheme.bodyLarge),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$siteLabel · Fuente: ${event.sourceRef}',
                    style: textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/site/${event.siteId}'),
                        icon: const Icon(Icons.menu_book_outlined, size: 17),
                        label: const Text('Ver ficha'),
                      ),
                    ),
                    if (event.relatedTrackId.isNotEmpty) ...[
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.push('/player/${event.relatedTrackId}'),
                          icon: const Icon(Icons.headphones_outlined, size: 17),
                          label: const Text('Escuchar'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
