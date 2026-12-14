import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tsp_platform/core/state/app_state.dart';
import 'package:tsp_platform/main.dart';

Future<void> _expectMeetsAllGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  testWidgets(
    'All primary routes and VerifyScreen pass WCAG contrast, tap target, and label guidelines',
    (WidgetTester tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(1280, 960);
      tester.view.devicePixelRatio = 1.0;

      try {

      // 1. Auth Gate Screen
      await tester.pumpWidget(const TspApp());
      await tester.pumpAndSettle();
      await _expectMeetsAllGuidelines(tester);

      // Verify Create Account tab & password toggle tooltip
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      await _expectMeetsAllGuidelines(tester);

      // 2. Signed-in Workspace screens
      final state = AppState()..enterDemoMode();
      for (final route in [
        '/home',
        '/projects',
        '/projects/proj-library-tech',
        '/checkins',
        '/artifacts',
      ]) {
        await tester.pumpWidget(
          TspApp(
            key: ValueKey('a11y-$route'),
            appState: state,
            initialLocation: route,
          ),
        );
        await tester.pumpAndSettle();
        await _expectMeetsAllGuidelines(tester);
      }

      // 3. Profile & Security Drawer
      await tester.tap(find.byTooltip('Profile & Security Settings'));
      await tester.pumpAndSettle();
      await _expectMeetsAllGuidelines(tester);
      await tester.tap(find.byTooltip('Close Profile and Security settings'));
      await tester.pumpAndSettle();

      // 4. Unauthenticated /verify/:token Screen
      final req = await state.createVerificationRequest(
        project: state.activeProject!,
        verifierRoleType: 'steward',
        verifierName: 'Ms. Rosa Ortiz',
        verifierTitle: 'Youth Services Librarian',
        verifierOrg: 'Eastside Branch Library',
      );
      await state.signOut();
      await tester.pumpWidget(
        TspApp(
          key: ValueKey('a11y-verify-${req.id}'),
          appState: state,
          initialLocation: '/verify/${req.id}',
        ),
      );
      await tester.pumpAndSettle();
      await _expectMeetsAllGuidelines(tester);
      } finally {
        handle.dispose();
        tester.view.resetPhysicalSize();
      }
    },
  );

  testWidgets(
    'Mobile 360px layout at 200% TextScaler has zero RenderFlex overflows across screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final state = AppState()..enterDemoMode();
      for (final route in [
        '/home',
        '/projects',
        '/projects/proj-library-tech',
        '/checkins',
        '/artifacts',
      ]) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 740),
              textScaler: TextScaler.linear(2.0),
            ),
            child: TspApp(
              key: ValueKey('scale-$route'),
              appState: state,
              initialLocation: route,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Unexpected overflow or exception on $route at 200% scale',
        );
      }
    },
  );

  testWidgets(
    'AuthGateScreen and AdaptiveScaffold expose headings, tooltips, and Tab focus traversal',
    (WidgetTester tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(1280, 960);
      tester.view.devicePixelRatio = 1.0;

      try {

      await tester.pumpWidget(const TspApp());
      await tester.pumpAndSettle();

      // Password toggle tooltip flips between Show password and Hide password
      expect(find.byTooltip('Show password'), findsOneWidget);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hide password'), findsOneWidget);

      // Heading semantics node present
      expect(
        tester.getSemantics(find.text('Sign In to TSP Workspace')),
        matchesSemantics(
          isHeader: true,
          label: 'Sign In to TSP Workspace',
        ),
      );

      // Keyboard Tab navigation moves primary focus cleanly
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNotNull);
      } finally {
        handle.dispose();
        tester.view.resetPhysicalSize();
      }
    },
  );
}
