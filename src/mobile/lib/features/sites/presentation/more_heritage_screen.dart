import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_navigation.dart';
import '../../../core/widgets/media_kind_badge.dart';
import '../data/sites_repository.dart';

class MoreHeritageScreen extends ConsumerWidget {
  const MoreHeritageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final sitesAsync = ref.watch(sitesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Más patrimonio')),
      body: sitesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (sites) {
          final extras = sites.where((s) => !s.isPrimary).toList();
          return ListView(
            padding: const EdgeInsets.all(AppConstants.spaceXl),
            children: [
              Text(
                'Complementos históricos y artísticos de la comarca de La Jara incluidos en el cuaderno yacimientos-toledo.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppConstants.spaceLg),
              for (final site in extras) ...[
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/site/${site.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                site.heroImage.assetPath,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: AppConstants.spaceMd,
                                left: AppConstants.spaceMd,
                                child: MediaKindBadge(kind: site.heroImage.kind),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppConstants.spaceLg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                site.chronologyLabel,
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.brandGold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(site.name, style: textTheme.titleLarge),
                              const SizedBox(height: 4),
                              Text(site.summary, style: textTheme.bodyMedium),
                              const SizedBox(height: AppConstants.spaceMd),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () => openGoogleMapsDirections(
                                        context,
                                        site,
                                      ),
                                      icon: const Icon(
                                        Icons.directions_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Cómo llegar'),
                                    ),
                                  ),
                                  const SizedBox(width: AppConstants.spaceSm),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () =>
                                          context.push('/site/${site.id}'),
                                      child: const Text('Ver ficha'),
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
                ),
                const SizedBox(height: AppConstants.spaceLg),
              ],
            ],
          );
        },
      ),
    );
  }
}
