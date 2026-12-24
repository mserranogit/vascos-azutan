import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/media_kind_badge.dart';
import '../../../core/widgets/section_header.dart';
import '../data/credits_repository.dart';

class CreditsScreen extends ConsumerWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final creditsAsync = ref.watch(creditsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Créditos y fuentes')),
      body: creditsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error al cargar créditos: $e')),
        data: (credits) => ListView(
          padding: const EdgeInsets.all(AppConstants.spaceXl),
          children: [
            SectionHeader(
              title: 'Fuente documental',
              subtitle:
                  '${credits.notebookName} (${credits.notebookSourceCount} fuentes)',
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spaceLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final h in credits.notebookHighlights)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('• $h', style: textTheme.bodyMedium),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.space2xl),
            const SectionHeader(title: 'Audioguías y mapas'),
            const SizedBox(height: AppConstants.spaceMd),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spaceLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Síntesis de voz', style: textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      '${credits.audioEngine} (${credits.audioVoices.join(", ")}). ${credits.audioProcessing}',
                      style: textTheme.bodyMedium,
                    ),
                    const Divider(height: 24),
                    Text('Cartografía offline', style: textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(credits.mapsTiles, style: textTheme.bodyMedium),
                    const SizedBox(height: 6),
                    Text(credits.mapsRouting, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.space2xl),
            const SectionHeader(
              title: 'Imágenes y recreaciones',
              subtitle: 'Atribución individual de fotografías y arte IA.',
            ),
            const SizedBox(height: AppConstants.spaceMd),
            for (final img in credits.images) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spaceMd),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          img.assetPath,
                          width: 72,
                          height: 54,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MediaKindBadge(kind: img.kind),
                            const SizedBox(height: 4),
                            Text(img.title, style: textTheme.titleSmall),
                            Text(
                              '${img.author} · ${img.license}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
            ],
          ],
        ),
      ),
    );
  }
}
