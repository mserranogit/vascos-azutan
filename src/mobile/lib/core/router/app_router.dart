import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/audio/presentation/audio_hub_screen.dart';
import '../../features/audio/presentation/full_player_screen.dart';
import '../../features/credits/presentation/credits_screen.dart';
import '../../features/map/presentation/offline_map_screen.dart';
import '../../features/sites/presentation/gallery_screen.dart';
import '../../features/sites/presentation/home_screen.dart';
import '../../features/sites/presentation/more_heritage_screen.dart';
import '../../features/sites/presentation/site_detail_screen.dart';
import '../../features/timeline/presentation/timeline_screen.dart';
import 'shell_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                name: 'map',
                builder: (context, state) => const OfflineMapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/audio',
                name: 'audio',
                builder: (context, state) => const AudioHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/timeline',
                name: 'timeline',
                builder: (context, state) => const TimelineScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/site/:id',
        name: 'site-detail',
        builder: (context, state) => SiteDetailScreen(
          siteId: state.pathParameters['id'] ?? 'vascos',
        ),
        routes: [
          GoRoute(
            path: 'gallery',
            name: 'site-gallery',
            builder: (context, state) => GalleryScreen(
              siteId: state.pathParameters['id'] ?? 'vascos',
              initialIndex: int.tryParse(state.uri.queryParameters['index'] ?? '') ?? 0,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/player/:trackId',
        name: 'full-player',
        builder: (context, state) => FullPlayerScreen(
          trackId: state.pathParameters['trackId'] ?? 'v01',
        ),
      ),
      GoRoute(
        path: '/heritage',
        name: 'more-heritage',
        builder: (context, state) => const MoreHeritageScreen(),
      ),
      GoRoute(
        path: '/credits',
        name: 'credits',
        builder: (context, state) => const CreditsScreen(),
      ),
    ],
  );
});
