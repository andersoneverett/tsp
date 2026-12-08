import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_gate_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/learning/learning_hub_screen.dart';
import '../../features/learning/lesson_viewer_screen.dart';
import '../../features/placements/placement_detail_screen.dart';
import '../../features/placements/placements_screen.dart';
import '../../features/reflections/reflections_screen.dart';
import '../../features/timelogs/timelogs_screen.dart';
import '../state/app_state.dart';
import '../widgets/adaptive_scaffold.dart';

GoRouter createAppRouter(AppState appState) {
  return GoRouter(
    initialLocation: '/auth',
    refreshListenable: appState,
    redirect: (BuildContext context, GoRouterState state) {
      final isAuthRoute = state.matchedLocation == '/auth';
      if (!appState.isSignedIn && !isAuthRoute) {
        return '/auth';
      }
      if (appState.isSignedIn && isAuthRoute) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthGateScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AdaptiveScaffold(
            currentLocation: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/placements',
            builder: (context, state) => const PlacementsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return PlacementDetailScreen(placementId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/timelogs',
            builder: (context, state) => const TimeLogsScreen(),
          ),
          GoRoute(
            path: '/reflections',
            builder: (context, state) => const ReflectionsScreen(),
          ),
          GoRoute(
            path: '/learning',
            builder: (context, state) => const LearningHubScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return LessonViewerScreen(moduleId: id);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
