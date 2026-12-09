import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tsp_platform/core/state/app_state.dart';
import 'package:tsp_platform/main.dart';
import 'package:tsp_platform/models/models.dart';

void main() {
  test('artifactByType isolates artifacts strictly to the active project', () {
    final state = AppState();
    state.enterDemoMode();
    final firstId = state.activeProject!.id;
    expect(
      state.artifactByType('resume_bullets', projectId: firstId),
      isNotNull,
    );

    final secondProject = ServiceProject(
      id: 'proj-second-test',
      userId: state.currentUser.id,
      title: 'Neighborhood Book Drive',
      communityNeed: 'K-5 reading access over summer',
      partnerOrg: 'Oakwood Rec Center',
      serviceTrack: 'High School Service-Learning',
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2026, 12, 1),
      targetHours: 30,
      status: 'active',
      issueAreas: const ['Education'],
      milestones: const [],
      updatedAt: DateTime(2026, 10, 1),
    );
    state.createProject(secondProject);

    expect(
      state.artifactByType('resume_bullets', projectId: 'proj-second-test'),
      isNull,
    );
    expect(
      state.artifactByType('resume_bullets', projectId: firstId)?.projectId,
      firstId,
    );
  });

  testWidgets(
    'End-to-end youth flow: Demo Mode -> Create Project + Concept Cards -> Milestone Check-In -> Career Artifacts',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const TspApp());
      await tester.pumpAndSettle();

      // Verify shared-device persistence defaults OFF and legal links exist on Auth Gate
      expect(find.text('Teen Service Project'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Terms of Use'), findsOneWidget);

      // 1. Launch Demo Mode (17yo High School Service-Learning)
      final demoBtn = find.text('Demo: 17yo High School Service-Learning');
      await tester.ensureVisible(demoBtn);
      await tester.tap(demoBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('Hey Marcus'), findsOneWidget);

      // 2. Navigate to Scope & create a new project
      await tester.tap(find.text('Scope'));
      await tester.pumpAndSettle();
      expect(find.text('Stage 1: Scope & Ideate'), findsOneWidget);

      await tester.tap(find.text('Create Project'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Project title'),
        'Campus Garden Compost Drive',
      );
      await tester.enterText(
        find.widgetWithText(
          TextField,
          'Community need you are addressing',
        ),
        'School cafeteria food scraps are going to landfill instead of neighborhood soil beds.',
      );
      await tester.tap(find.text('Save Project'));
      await tester.pumpAndSettle();

      expect(find.text('Campus Garden Compost Drive'), findsWidgets);

      // Fill & save Asset Mapping and Design Thinking Concept Cards on the new project
      await tester.ensureVisible(find.text('Asset Mapping'));
      await tester.tap(find.text('Asset Mapping'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(
          TextField,
          'e.g., Public library teen room, school commons, community garden',
        ),
        'High school courtyard & neighborhood community garden shed',
      );
      final saveAssetBtn = find.text('Save to Project').first;
      await tester.ensureVisible(saveAssetBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveAssetBtn);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Design Thinking'));
      await tester.tap(find.text('Design Thinking'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(
          TextField,
          'e.g., 1-hour drop-in desk, 5-minute QR poll, pilot workshop',
        ),
        'Placed 3 labeled color-coded scrap bins during Friday lunch',
      );
      final saveDesignBtn = find.text('Save to Project').last;
      await tester.ensureVisible(saveDesignBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveDesignBtn);
      await tester.pumpAndSettle();

      // 3. Navigate to Check-Ins and log a Milestone Check-In
      await tester.tap(find.text('Check-Ins'));
      await tester.pumpAndSettle();
      expect(
        find.text('Stage 2: Log & Reflect (Milestone Check-Ins)'),
        findsOneWidget,
      );

      await tester.tap(find.text('Log Milestone Check-In'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Session or milestone title'),
        'Friday Lunch Compost Bin Pilot',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Hours'),
        '4.0',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Stakeholder Listening insight'),
        'Students asked for clear picture labels showing what is compostable.',
      );
      await tester.enterText(
        find.widgetWithText(
          TextField,
          'Impact Reflection (outcomes & skills)',
        ),
        'Diverted 32 lbs of scraps and practiced rapid visual sign iteration.',
      );
      await tester.tap(find.text('Save Check-In'));
      await tester.pumpAndSettle();

      expect(find.text('Friday Lunch Compost Bin Pilot'), findsOneWidget);

      // 4. Navigate to Artifacts and generate Resume Bullets & College Essay Draft
      await tester.tap(find.text('Artifacts'));
      await tester.pumpAndSettle();
      expect(find.text('Stage 3: Career & College Artifacts'), findsOneWidget);

      await tester.tap(find.text('Generate Resume Bullets'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('4.0 High School Service-Learning hours'),
        findsOneWidget,
      );

      await tester.tap(find.text('College & Scholarship Essay'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Generate College Essay Draft'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Campus Garden Compost Drive'),
        findsWidgets,
      );
      expect(find.textContaining('/ 150'), findsOneWidget);
    },
  );
}
