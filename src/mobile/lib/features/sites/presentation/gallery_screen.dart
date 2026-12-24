import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/media_kind_badge.dart';
import '../../credits/data/credits_repository.dart';
import '../data/sites_repository.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({
    required this.siteId,
    this.initialIndex = 0,
    super.key,
  });

  final String siteId;
  final int initialIndex;

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  late PageController _controller;
  late int _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final site = ref.watch(siteByIdProvider(widget.siteId));
    final credits = ref.watch(creditsProvider).asData?.value;

    if (site == null || site.images.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF181410),
        appBar: AppBar(
          backgroundColor: const Color(0xFF181410),
          foregroundColor: AppColors.inkOnBrand,
          title: const Text('Galería'),
        ),
        body: const Center(
          child: Text(
            'No hay imágenes disponibles.',
            style: TextStyle(color: AppColors.inkOnBrand),
          ),
        ),
      );
    }

    final safeIdx = _current.clamp(0, site.images.length - 1);
    final activeImg = site.images[safeIdx];
    final credit = credits?.creditForAsset(activeImg.assetPath);

    return Scaffold(
      backgroundColor: const Color(0xFF181410),
      appBar: AppBar(
        backgroundColor: const Color(0xFF181410),
        foregroundColor: AppColors.inkOnBrand,
        title: Text(
          site.name,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.inkOnBrand,
              ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spaceLg),
            child: Center(
              child: Text(
                '${safeIdx + 1} / ${site.images.length}',
                style: AppTypography.tabularNumber.copyWith(
                  color: const Color(0xFFE5DAC7),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: site.images.length,
              onPageChanged: (index) => setState(() => _current = index),
              itemBuilder: (context, index) {
                final img = site.images[index];
                return InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Center(
                    child: Image.asset(
                      img.assetPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.spaceXl),
              color: const Color(0xFF211C17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MediaKindBadge(kind: activeImg.kind),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    activeImg.caption,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.inkOnBrand,
                        ),
                  ),
                  if (credit != null) ...[
                    const SizedBox(height: AppConstants.spaceXs),
                    Text(
                      '${credit.author} · ${credit.license}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFFC9BEA9),
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
