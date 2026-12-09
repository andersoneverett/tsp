import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/artifacts/artifacts_screen.dart';
import '../../features/auth/auth_gate_screen.dart';
import '../../features/checkins/checkins_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/projects/project_detail_screen.dart';
import '../../features/projects/projects_screen.dart';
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
            path: '/projects',
            builder: (context, state) => const ProjectsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return ProjectDetailScreen(projectId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/checkins',
            builder: (context, state) => const CheckInsScreen(),
          ),
          GoRoute(
            path: '/artifacts',
            builder: (context, state) => const ArtifactsScreen(),
          ),
        ],
      ),
    ],
  );
}
