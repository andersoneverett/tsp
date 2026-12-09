import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/artifacts/artifacts_screen.dart';
import '../../features/auth/auth_gate_screen.dart';
import '../../features/checkins/checkins_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/projects/project_detail_screen.dart';
import '../../features/projects/projects_screen.dart';
import '../../features/verify/verify_screen.dart';
import '../state/app_state.dart';
import '../widgets/adaptive_scaffold.dart';

GoRouter createAppRouter(
  AppState appState, {
  String? initialLocation,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: appState,
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.uri.path;
      if (path.startsWith('/verify/')) {
        return null;
      }
      final isAuthRoute = path == '/auth';
      if (!appState.isSignedIn && !isAuthRoute) {
        return '/auth';
      }
      if (appState.isSignedIn && (isAuthRoute || path == '/')) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthGateScreen(),
      ),
      GoRoute(
        path: '/verify/:token',
        builder: (context, state) => VerifyScreen(
          token: state.pathParameters['token'] ?? '',
        ),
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
                  final tab = int.tryParse(
                        state.uri.queryParameters['tab'] ?? '',
                      ) ??
                      0;
                  return ProjectDetailScreen(projectId: id, initialTab: tab);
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
