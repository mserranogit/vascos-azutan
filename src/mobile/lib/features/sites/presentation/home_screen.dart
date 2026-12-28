import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_navigation.dart';
import '../../../core/widgets/media_kind_badge.dart';
import '../../../core/widgets/section_header.dart';
import '../../audio/data/tracks_repository.dart';
import '../data/sites_repository.dart';
import '../domain/site_models.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final sitesAsync = ref.watch(sitesProvider);
    final tracks = ref.watch(tracksProvider).asData?.value ?? const [];

    return Scaffold(
      body: SafeArea(
        child: sitesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spaceXl),
              child: Text('Error al cargar los datos: $e'),
            ),
          ),
          data: (sites) {
            final primarySites =
                sites.where((s) => s.isPrimary).toList(growable: false);
            final extraSites =
                sites.where((s) => !s.isPrimary).toList(growable: false);
            final routeSites = sites
                .where((s) => s.routeOrder != null)
                .toList()
              ..sort((a, b) => a.routeOrder!.compareTo(b.routeOrder!));
            final totalSec =
                tracks.fold<int>(0, (acc, t) => acc + t.durationSeconds);
            final totalMin = (totalSec / 60).round();

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spaceXl,
                AppConstants.spaceLg,
                AppConstants.spaceXl,
                AppConstants.space3xl,
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: textTheme.displaySmall,
                          ),
                          const SizedBox(height: AppConstants.spaceXs),
                          Text(
                            'Azután · Navalmoralejo · Vascos · Belvís de la Jara',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const _OfflinePill(),
                  ],
                ),
                const SizedBox(height: AppConstants.spaceXl),
                _DaySummaryStrip(
                  siteCount: sites.length,
                  trackCount: tracks.length,
                  totalMinutes: totalMin,
                  onTapMap: () => context.go('/map'),
                  onTapAudio: () => context.go('/audio'),
                ),
                const SizedBox(height: AppConstants.space2xl),
                _RouteItineraryCard(
                  routeSites: routeSites,
                  onTapMap: () => context.go('/map'),
                  onTapSite: (id) => context.push('/site/$id'),
                ),
                const SizedBox(height: AppConstants.space2xl),
                const SectionHeader(
                  title: 'Yacimientos principales',
                  subtitle: 'Dos visitas imprescindibles en el oeste de Toledo.',
                ),
                const SizedBox(height: AppConstants.spaceLg),
                for (final site in primarySites) ...[
                  _HeroSiteCard(
                    site: site,
                    trackCount: tracks.where((t) => t.siteId == site.id).length,
                    onTap: () => context.push('/site/${site.id}'),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                ],
                const SizedBox(height: AppConstants.spaceSm),
                SectionHeader(
                  title: 'Paradas y más patrimonio',
                  subtitle: 'Pueblos, centro de interpretación y arte de La Jara.',
                  trailing: TextButton(
                    onPressed: () => context.push('/heritage'),
                    child: const Text('Ver todo'),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                for (final site in extraSites) ...[
                  _CompactHeritageTile(
                    site: site,
                    onTap: () => context.push('/site/${site.id}'),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                ],
                const SizedBox(height: AppConstants.spaceLg),
                Center(
                  child: TextButton.icon(
                    onPressed: () => context.push('/credits'),
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: const Text('Créditos, fuentes y licencias'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RouteItineraryCard extends StatelessWidget {
  const _RouteItineraryCard({
    required this.routeSites,
    required this.onTapMap,
    required this.onTapSite,
  });

  final List<Site> routeSites;
  final VoidCallback onTapMap;
  final ValueChanged<String> onTapSite;

  static const _legLabels = [
    'Inicio',
    '+3,6 km',
    '+6,6 km',
    '+6,9 km',
    '+19,6 km',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: AppColors.brandOliveSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        side: BorderSide(
          color: AppColors.brandOlive.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTapMap,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.brandOlive,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.route_outlined,
                      color: AppColors.inkOnBrand,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recorrido de la ruta · 36,7 km offline',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.brandOlive,
                          ),
                        ),
                        Text(
                          '5 paradas · Pulsa para ver el mapa completo',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.map_outlined,
                    color: AppColors.brandOlive,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            for (int i = 0; i < routeSites.length; i++) ...[
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onTapSite(routeSites[i].id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: switch (routeSites[i].id) {
                            'vascos' => AppColors.brandTerracotta,
                            'dolmen-azutan' => AppColors.brandOlive,
                            'pueblo-azutan' => const Color(0xFF2B6CB0),
                            'centro-interpretacion' => const Color(0xFF6B46C1),
                            'belvis-jara' => const Color(0xFF0F766E),
                            _ => AppColors.brandGold,
                          },
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${routeSites[i].routeOrder ?? i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: Text(
                          routeSites[i].id == 'centro-interpretacion'
                              ? 'C.I. Vascos (Navalmoralejo)'
                              : routeSites[i].name,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.inkPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (i < _legLabels.length)
                        Text(
                          _legLabels[i],
                          style: AppTypography.tabularNumber.copyWith(
                            fontSize: 11,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      const Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: AppColors.inkSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OfflinePill extends StatelessWidget {
  const _OfflinePill();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Contenido disponible 100 % sin conexión',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.brandOliveSoft,
          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
          border: Border.all(
            color: AppColors.brandOlive.withValues(alpha: 0.25),
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.offline_pin_outlined,
              size: 16,
              color: AppColors.brandOlive,
            ),
            SizedBox(width: 4),
            Text(
              '100 % offline',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.brandOlive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaySummaryStrip extends StatelessWidget {
  const _DaySummaryStrip({
    required this.siteCount,
    required this.trackCount,
    required this.totalMinutes,
    required this.onTapMap,
    required this.onTapAudio,
  });

  final int siteCount;
  final int trackCount;
  final int totalMinutes;
  final VoidCallback onTapMap;
  final VoidCallback onTapAudio;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricTile(
            icon: Icons.place_outlined,
            value: '$siteCount sitios',
            label: 'En mapa offline',
            onTap: onTapMap,
          ),
        ),
        const SizedBox(width: AppConstants.spaceMd),
        Expanded(
          child: _MetricTile(
            icon: Icons.headphones_outlined,
            value: '$trackCount audios',
            label: '$totalMinutes min en total',
            onTap: onTapAudio,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceMd,
            vertical: AppConstants.spaceMd,
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.brandTerracotta),
              const SizedBox(width: AppConstants.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: AppTypography.tabularNumber.copyWith(
                        fontSize: 15,
                        color: AppColors.inkPrimary,
                      ),
                    ),
                    Text(
                      label,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSiteCard extends StatelessWidget {
  const _HeroSiteCard({
    required this.site,
    required this.trackCount,
    required this.onTap,
  });

  final Site site;
  final int trackCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hero = site.heroImage;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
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
                          Color(0x22000000),
                          Color(0x00000000),
                          Color(0xAA1C1610),
                        ],
                        stops: [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppConstants.spaceMd,
                    left: AppConstants.spaceMd,
                    child: MediaKindBadge(kind: hero.kind),
                  ),
                  Positioned(
                    bottom: AppConstants.spaceMd,
                    left: AppConstants.spaceLg,
                    right: AppConstants.spaceLg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          site.chronologyLabel,
                          style: textTheme.labelMedium?.copyWith(
                            color: const Color(0xFFF3E4C6),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          site.name,
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.inkOnBrand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          site.subtitle,
                          style: textTheme.titleSmall,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandTerracottaSoft,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusPill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.headphones_outlined,
                              size: 13,
                              color: AppColors.brandTerracotta,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$trackCount pistas',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandTerracotta,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    site.summary,
                    style: textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: AppColors.statusAlert,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          site.visitInfo.warning,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.statusAlert,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              openGoogleMapsDirections(context, site),
                          icon: const Icon(Icons.directions_outlined, size: 18),
                          label: const Text('Cómo llegar'),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onTap,
                          child: const Text('Ver guía'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactHeritageTile extends StatelessWidget {
  const _CompactHeritageTile({
    required this.site,
    required this.onTap,
  });

  final Site site;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hero = site.heroImage;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            SizedBox(
              width: 104,
              height: 92,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(hero.assetPath, fit: BoxFit.cover),
                  if (hero.kind == MediaKind.aiRecreation)
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.badgeAiRecreation.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'IA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceMd,
                  vertical: AppConstants.spaceSm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      site.name,
                      style: textTheme.titleMedium?.copyWith(fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      site.subtitle,
                      style: textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Cómo llegar en Google Maps',
              color: AppColors.brandOlive,
              onPressed: () => openGoogleMapsDirections(context, site),
              icon: const Icon(Icons.directions_outlined),
            ),
            const Padding(
              padding: EdgeInsets.only(right: AppConstants.spaceSm),
              child: Icon(Icons.chevron_right, color: AppColors.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
