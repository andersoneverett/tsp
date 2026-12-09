import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tsp_platform/core/state/app_state.dart';
import 'package:tsp_platform/main.dart';
import 'package:tsp_platform/models/models.dart';
import 'package:tsp_platform/services/artifact_builder_service.dart';
import 'package:tsp_platform/services/seed_data.dart';

void main() {
  test('ArtifactBuilderService builds deterministic grounded drafts', () {
    const builder = ArtifactBuilderService();
    final bundle = SeedData.highSchoolSample();
    final project = bundle.projects.first;

    final bullets = builder.buildResumeBullets(
      bundle.profile,
      project,
      bundle.checkIns,
    );
    expect(bullets, contains('• Host After-School Tech Drop-In Clinics'));
    expect(bullets, contains('24.5 High School Graduation Requirement hours'));

    final essay = builder.buildCommonAppAndEssayScaffold(
      bundle.profile,
      project,
      bundle.checkIns,
    );
    expect(essay.commonApp150.length, lessThanOrEqualTo(150));
    expect(essay.essayScaffold, contains('1. Community Assets Mapped'));
    expect(essay.essayScaffold, contains('2. Stakeholder Listening'));
    expect(essay.essayScaffold, contains('3. Action & Pivot'));
    expect(essay.essayScaffold, contains('4. Community Continuity'));

    final summary = builder.buildVerifiedPortfolioSummary(
      bundle.profile,
      project,
      bundle.checkIns,
    );
    expect(summary, contains('VERIFIED HIGH SCHOOL SERVICE-LEARNING SUMMARY'));
    expect(summary, contains('Advisor / Community Steward Sign-Off:'));
  });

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
      serviceTrack: 'High School Graduation Requirement',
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
    'End-to-end high school flow: Sign-In Gate -> Preview -> Create Project + Concept Cards -> Check-In -> Artifacts',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const TspApp());
      await tester.pumpAndSettle();

      // Verify clean single-card Sign In / Create Account entry with zero offline cache switch
      expect(find.text('Sign In to TSP Workspace'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Terms of Use'), findsOneWidget);
      expect(find.text('Save drafts offline on this device'), findsNothing);

      // 1. Launch single High School Preview via subtle reviewer link
      final previewLink = find.text(
        'Educator or reviewer? Preview sample high school workspace',
      );
      await tester.ensureVisible(previewLink);
      await tester.tap(previewLink);
      await tester.pumpAndSettle();
      expect(find.text('Sample High School Preview'), findsOneWidget);
      expect(find.text('Exit Preview'), findsOneWidget);
      expect(find.textContaining('Hey Marcus'), findsOneWidget);
      expect(find.text('24.5/60 hrs'), findsOneWidget);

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
      await tester.pump();
      expect(find.text('Saving...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
      expect(find.text('All changes saved'), findsOneWidget);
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

      // 4. Navigate to Artifacts and build deterministic Resume Bullets & Common App Outline
      await tester.tap(find.text('Artifacts'));
      await tester.pumpAndSettle();
      expect(find.text('Stage 3: Career & College Artifacts'), findsOneWidget);
      expect(
        find.text('Editable Draft — Review & Personalize'),
        findsOneWidget,
      );

      await tester.tap(find.text('Build Draft from Logs'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('4.0 High School Graduation Requirement hours'),
        findsOneWidget,
      );

      await tester.tap(find.text('Common App & Essay Outline'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Build Draft from Logs'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('1. Community Assets Mapped'),
        findsOneWidget,
      );
      expect(
        find.textContaining('2. Stakeholder Listening'),
        findsOneWidget,
      );
      expect(find.textContaining('/ 150'), findsOneWidget);

      await tester.tap(find.text('Verified Service Summary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Build Draft from Logs'));
      await tester.pumpAndSettle();
      expect(find.text('Print / Save PDF'), findsOneWidget);
    },
  );
}
