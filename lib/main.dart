import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/url_strategy.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
  configureUrlStrategy();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Shared-device safeguard: keep Firestore web offline caching OFF by default
    // so students using library/school Chromebooks leave zero local caches.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  } catch (_) {
    // Allow Demo Mode or public verification routes to run cleanly if init fails.
  }

  runApp(const TspApp());
}

class TspApp extends StatefulWidget {
  const TspApp({
    super.key,
    this.appState,
    this.initialLocation,
  });

  final AppState? appState;
  final String? initialLocation;

  @override
  State<TspApp> createState() => _TspAppState();
}

class _TspAppState extends State<TspApp> {
  late final AppState _appState;
  late final bool _ownsAppState;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _ownsAppState = widget.appState == null;
    _appState = widget.appState ?? AppState();
    _router = createAppRouter(
      _appState,
      initialLocation: widget.initialLocation,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsAppState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _appState,
      child: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) {
          return MaterialApp.router(
            title: 'TSP — Teen Service Project',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            highContrastTheme: AppTheme.highContrastLight,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
