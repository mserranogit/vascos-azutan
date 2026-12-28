import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_navigation.dart';
import '../../../core/widgets/media_kind_badge.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/visit_alert_banner.dart';
import '../../audio/data/tracks_repository.dart';
import '../data/sites_repository.dart';
import '../domain/site_models.dart';

class SiteDetailScreen extends ConsumerWidget {
  const SiteDetailScreen({
    required this.siteId,
    super.key,
  });

  final String siteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sitesAsync = ref.watch(sitesProvider);
    final tracks = ref.watch(tracksForSiteProvider(siteId));
    final textTheme = Theme.of(context).textTheme;

    return sitesAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error al cargar la ficha: $e')),
      ),
      data: (sites) {
        final site = sites.where((s) => s.id == siteId).firstOrNull;
        if (site == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Yacimiento no encontrado.')),
          );
        }

        final hero = site.heroImage;
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 270,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.surfaceCanvas,
                foregroundColor: AppColors.inkOnBrand,
                iconTheme: const IconThemeData(color: AppColors.inkOnBrand),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(56, 0, 16, 16),
                  title: Text(
                    site.name,
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.inkOnBrand,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: GestureDetector(
                    onTap: () => context.push('/site/${site.id}/gallery?index=0'),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'site-hero-${site.id}',
                          child: Image.asset(
                            hero.assetPath,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x66000000),
                                Color(0x00000000),
                                Color(0xCC1C1610),
                              ],
                              stops: [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 58,
                          left: AppConstants.spaceLg,
                          child: MediaKindBadge(kind: hero.kind),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceXl,
                  AppConstants.spaceLg,
                  AppConstants.spaceXl,
                  AppConstants.space3xl,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(site.subtitle, style: textTheme.titleMedium),
                    const SizedBox(height: AppConstants.spaceXs),
                    Text(
                      '${site.municipality} · ${site.place}',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    Wrap(
                      spacing: AppConstants.spaceSm,
                      runSpacing: AppConstants.spaceSm,
                      children: [
                        if (site.routeOrder != null)
                          _MetaChip(
                            icon: Icons.route_outlined,
                            label: 'Parada ${site.routeOrder} de 5 en la ruta',
                          ),
                        _MetaChip(
                          icon: Icons.history_edu_outlined,
                          label: site.chronologyLabel,
                        ),
                        _MetaChip(
                          icon: Icons.verified_outlined,
                          label: site.bicStatus,
                        ),
                        if (site.areaSummary.isNotEmpty)
                          _MetaChip(
                            icon: Icons.straighten_outlined,
                            label: site.areaSummary,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                    Text(site.summary, style: textTheme.bodyLarge),
                    const SizedBox(height: AppConstants.spaceLg),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () =>
                                openGoogleMapsDirections(context, site),
                            icon: const Icon(
                              Icons.directions_outlined,
                              size: 19,
                            ),
                            label: const Text('Cómo llegar'),
                          ),
                        ),
                        if (tracks.isNotEmpty) ...[
                          const SizedBox(width: AppConstants.spaceSm),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  context.push('/player/${tracks.first.id}'),
                              icon: const Icon(
                                Icons.headphones_outlined,
                                size: 19,
                              ),
                              label: const Text('Escuchar'),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                    VisitAlertBanner(
                      title: 'Acceso y visita',
                      message: site.visitInfo.warning,
                      icon: Icons.warning_amber_rounded,
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    _VisitInfoCard(site: site),
                    if (tracks.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.space2xl),
                      SectionHeader(
                        title: 'Audioguías in situ',
                        subtitle:
                            '${tracks.length} píldoras cortas listas para oír sin cobertura.',
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      for (final track in tracks) ...[
                        Card(
                          child: ListTile(
                            minVerticalPadding: 12,
                            leading: CircleAvatar(
                              backgroundColor: AppColors.brandTerracottaSoft,
                              foregroundColor: AppColors.brandTerracotta,
                              child: Text(
                                '${track.order}',
                                style: AppTypography.tabularNumber,
                              ),
                            ),
                            title: Text(
                              track.title,
                              style: textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              '${track.formattedDuration} · ${track.summary}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall,
                            ),
                            trailing: const Icon(
                              Icons.play_circle_fill_rounded,
                              color: AppColors.brandTerracotta,
                              size: 30,
                            ),
                            onTap: () => context.push('/player/${track.id}'),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceSm),
                      ],
                    ],
                    const SizedBox(height: AppConstants.space2xl),
                    SectionHeader(
                      title: 'Galería',
                      subtitle: 'Fotos reales y recreaciones históricas (IA).',
                      trailing: TextButton(
                        onPressed: () =>
                            context.push('/site/${site.id}/gallery?index=0'),
                        child: const Text('Ampliar'),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    SizedBox(
                      height: 150,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: site.images.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppConstants.spaceMd),
                        itemBuilder: (context, idx) {
                          final img = site.images[idx];
                          return GestureDetector(
                            onTap: () => context
                                .push('/site/${site.id}/gallery?index=$idx'),
                            child: SizedBox(
                              width: 210,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusCard,
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.asset(
                                      img.assetPath,
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: MediaKindBadge(kind: img.kind),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppConstants.space2xl),
                    const SectionHeader(
                      title: 'Historia y arqueología',
                      subtitle: 'Síntesis del cuaderno yacimientos-toledo.',
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    for (final section in site.sections) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppConstants.spaceLg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(section.title, style: textTheme.titleLarge),
                              const SizedBox(height: AppConstants.spaceSm),
                              Text(section.body, style: textTheme.bodyLarge),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                    ],
                    if (site.conservationNote.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.spaceSm),
                      VisitAlertBanner(
                        title: 'Estado de conservación',
                        message: site.conservationNote,
                        icon: Icons.shield_outlined,
                        isWarning: false,
                      ),
                    ],
                    if (site.discrepancies.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.spaceLg),
                      Card(
                        child: ExpansionTile(
                          shape: const Border(),
                          collapsedShape: const Border(),
                          leading: const Icon(
                            Icons.fact_check_outlined,
                            color: AppColors.brandGold,
                          ),
                          title: Text(
                            'Discrepancias y notas entre fuentes',
                            style: textTheme.titleSmall,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            AppConstants.spaceLg,
                            0,
                            AppConstants.spaceLg,
                            AppConstants.spaceLg,
                          ),
                          children: [
                            for (final d in site.discrepancies)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('• '),
                                    Expanded(
                                      child: Text(d, style: textTheme.bodySmall),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppConstants.space2xl),
                    const SectionHeader(title: 'Fuentes de este sitio'),
                    const SizedBox(height: AppConstants.spaceSm),
                    for (final s in site.sources)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('• $s', style: textTheme.bodySmall),
                      ),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.inkSecondary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitInfoCard extends StatelessWidget {
  const _VisitInfoCard({required this.site});

  final Site site;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final coordsText =
        '${site.coordinates.lat.toStringAsFixed(6)}, ${site.coordinates.lng.toStringAsFixed(6)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(
              icon: Icons.schedule_outlined,
              label: 'Horario',
              value: site.visitInfo.schedule,
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.confirmation_number_outlined,
              label: 'Entrada',
              value: site.visitInfo.price,
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.directions_car_outlined,
              label: 'Cómo llegar',
              value: site.visitInfo.access,
            ),
            if (site.visitInfo.contact.isNotEmpty &&
                site.visitInfo.contact != '—') ...[
              const Divider(height: 20),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: 'Contacto',
                value: site.visitInfo.contact,
              ),
            ],
            const Divider(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.my_location_outlined,
                  size: 18,
                  color: AppColors.brandOlive,
                ),
                const SizedBox(width: AppConstants.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.coordinates.isApproximate
                            ? 'Coordenadas (aproximadas)'
                            : 'Coordenadas',
                        style: textTheme.labelMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        site.coordinates.label,
                        style: AppTypography.tabularNumber.copyWith(
                          fontSize: 14,
                          color: AppColors.inkPrimary,
                        ),
                      ),
                      Text(
                        site.coordinates.utmLabel,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Copiar coordenadas',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: coordsText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Coordenadas copiadas: $coordsText'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.brandOlive),
        const SizedBox(width: AppConstants.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: textTheme.labelMedium),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
