import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tsp_platform/core/state/app_state.dart';
import 'package:tsp_platform/main.dart';
import 'package:tsp_platform/models/models.dart';
import 'package:tsp_platform/services/artifact_builder_service.dart';
import 'package:tsp_platform/services/seed_data.dart';

void main() {
  test('ArtifactBuilderService.buildStewardHandoffBrief builds grounded steward operational doc', () {
    const builder = ArtifactBuilderService();
    final bundle = SeedData.highSchoolSample();
    final project = bundle.projects.first;

    final handoff = builder.buildStewardHandoffBrief(
      bundle.profile,
      project,
      bundle.checkIns,
    );
    expect(handoff, contains('COMMUNITY STEWARD HANDOFF BRIEF'));
    expect(handoff, contains('Ms. Rosa Ortiz'));
    expect(handoff, contains('5-Bucket Mapped ABCD Community Assets (5)'));
    expect(handoff, contains('Key Community Contacts & Listening Partners'));
    expect(handoff, contains('9th-grade homework club students'));
    expect(handoff, contains('Printed 25 laminated bilingual tip cards (v2)'));
    expect(handoff, contains('Sustainability & Continuity Handoff Plan'));
    expect(handoff, contains('Steward Continuity Acknowledgment'));
  });

  test('VerificationRequest token generation, sign-off payload, expiry & modification detection', () {
    final tokenA = VerificationRequest.generateToken();
    final tokenB = VerificationRequest.generateToken();
    expect(tokenA.length, 32);
    expect(RegExp(r'^[A-Za-z0-9]{32}$').hasMatch(tokenA), isTrue);
    expect(tokenA, isNot(equals(tokenB)));

    final created = DateTime(2026, 4, 1);
    final req = VerificationRequest(
      id: tokenA,
      userId: 'user-1',
      projectId: 'proj-1',
      verifierRoleType: VerificationRequest.roleSteward,
      verifierName: 'Ms. Rosa Ortiz',
      verifierTitle: 'Youth Services Librarian',
      verifierOrg: 'Eastside Branch Library',
      verifierEmail: 'rosa@library.org',
      status: VerificationRequest.statusVerified,
      studentName: 'Marcus Alvarez',
      serviceTrack: 'High School Graduation Requirement',
      projectTitle: 'Neighborhood Tech Desk',
      partnerOrg: 'Eastside Branch Library',
      dateRange: 'Feb 1, 2026 – May 15, 2026',
      snapshotTotalHours: 24.5,
      hoursByCategory: const {'Direct Service': 18.5, 'Planning & Outreach': 6.0},
      completedStages: const ['Stage 1: Foundation', 'Stage 2: 5-Asset Map'],
      mappedAssetCount: 5,
      handoffPlanSummary: 'Trained sophomores',
      evidenceHighlights: const ['25 bilingual cards printed'],
      signedName: 'Rosa Ortiz',
      verifiedAt: DateTime(2026, 4, 2),
      createdAt: created,
      expiresAt: created.add(const Duration(days: 30)),
    );

    expect(req.verifyUrl, 'https://app.teenserviceproject.org/verify/$tokenA');
    expect(req.isModifiedSinceVerification(24.5), isFalse);
    expect(req.isModifiedSinceVerification(27.0), isTrue);
    expect(req.isExpired, isTrue); // April 2026 + 30 days < Dec 2026

    final signOffPayload = VerificationRequest.toAdultSignOffUpdate(
      signedName: 'Rosa Ortiz',
      endorsementNote: 'Reliable and proactive mentor.',
      verifiedAt: DateTime(2026, 4, 2),
    );
    expect(
      signOffPayload.keys.toSet(),
      equals({'status', 'signedName', 'endorsementNote', 'verifiedAt'}),
    );
    expect(signOffPayload['status'], 'verified');
  });

  test('ServiceProject 4-stage ABCD progression tracks stages 1 through 4', () {
    final base = ServiceProject(
      id: 'proj-stage-test',
      userId: 'user-1',
      title: 'Neighborhood Compost Loop',
      communityNeed: 'Divert cafeteria food scraps into garden soil',
      partnerOrg: 'Oakwood Community Garden',
      serviceTrack: 'High School Graduation Requirement',
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2026, 12, 15),
      targetHours: 40,
      status: 'active',
      issueAreas: const ['Environment'],
      milestones: const [],
      updatedAt: DateTime(2026, 10, 1),
    );

    expect(base.currentStage, 1);
    expect(base.completedStageLabels, isEmpty);

    final withStage1 = base.copyWith(
      conceptResponses: {
        ConceptCardCatalog.stage1Foundation: {
          'motivation': 'I care about cutting school food waste.',
        },
      },
    );
    expect(withStage1.isStage1Complete, isTrue);
    expect(withStage1.currentStage, 2);

    final fiveAssets = List.generate(
      5,
      (i) => CommunityAsset(
        id: 'asset-$i',
        name: 'Local Asset $i',
        bucket: CommunityAsset.buckets[i],
        strengthNote: 'Supports local compost collection',
      ),
    );
    final withStage2 = withStage1.copyWith(
      mappedAssets: fiveAssets,
      conceptResponses: {
        ...withStage1.conceptResponses,
        ConceptCardCatalog.stage2Assets: {
          'mobilize_plan': 'Partner with cafeteria custodians and garden lead.',
        },
      },
    );
    expect(withStage2.isStage2Complete, isTrue);
    expect(withStage2.currentStage, 3);

    final withStage3 = withStage2.copyWith(
      stewardName: 'Ms. Rosa Ortiz',
      handoffPlan: 'Trained sophomore co-leads and shared bin checklist.',
      conceptResponses: {
        ...withStage2.conceptResponses,
        ConceptCardCatalog.stage3Charter: {
          'charter_focus': 'Pilot 3 scrap bins during Friday lunch.',
        },
      },
    );
    expect(withStage3.isStage3Complete, isTrue);
    expect(withStage3.currentStage, 4);

    final withStage4 = withStage3.copyWith(
      handoffCompleted: true,
      conceptResponses: {
        ...withStage3.conceptResponses,
        ConceptCardCatalog.stage4Sustain: {
          'what_stays': 'Junior eco-club continues weekly pickups.',
        },
      },
    );
    expect(withStage4.isStage4Complete, isTrue);
    expect(withStage4.currentStage, 4);
    expect(withStage4.completedStageLabels.length, 4);
  });

  test(
    'ArtifactBuilderService grounds drafts in 5-bucket assets, steward, advisor & evidence',
    () {
      const builder = ArtifactBuilderService();
      final bundle = SeedData.highSchoolSample();
      final project = bundle.projects.first;

      expect(project.mappedAssets.length, 5);
      expect(project.stewardName, 'Ms. Rosa Ortiz');
      expect(project.advisorName, 'Ms. Elena Vance');

      final bullets = builder.buildResumeBullets(
        bundle.profile,
        project,
        bundle.checkIns,
      );
      expect(bullets, contains('• Host After-School Tech Drop-In Clinics'));
      expect(bullets, contains('24.5 High School Graduation Requirement hours'));
      expect(bullets, contains('• Mapped 5 community assets'));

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
      expect(essay.essayScaffold, contains('Ms. Ortiz'));

      final summary = builder.buildVerifiedPortfolioSummary(
        bundle.profile,
        project,
        bundle.checkIns,
      );
      expect(summary, contains('VERIFIED HIGH SCHOOL SERVICE-LEARNING SUMMARY'));
      expect(summary, contains('Educator / Guidance Counselor: Ms. Elena Vance'));
      expect(summary, contains('Steward: Ms. Rosa Ortiz'));
      expect(summary, contains('Engaged:'));
      expect(summary, contains('Evidence:'));
    },
  );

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
    'End-to-end Phase 2 flow: Sign-In Gate -> 4-Stage Tracker -> Project + Quick Check -> 5-Bucket Assets & Charter -> Check-In -> Artifacts',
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

      // 1. Launch single High School Preview & verify 4-Stage Curriculum Tracker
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
      expect(
        find.text('4-Stage ABCD Curriculum Tracker (Modules 1–11)'),
        findsOneWidget,
      );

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

      // Expand Stage 1 lab, pass Quick Check to unlock reflection prompts, and test debounced auto-save
      await tester.ensureVisible(find.text('ABCD Mindset & Personal Narrative'));
      await tester.tap(find.text('ABCD Mindset & Personal Narrative'));
      await tester.pumpAndSettle();

      final quickCheckOption = find.text(
        '“Our library already runs a busy study hour; pairing CS Club peers with librarians can turn it into collaborative Chromebook coaching.”',
      );
      await tester.ensureVisible(quickCheckOption);
      await tester.tap(quickCheckOption);
      await tester.pumpAndSettle();
      expect(find.textContaining('Spot on!'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(
          TextField,
          'Why does this community issue matter to you personally?',
        ),
        'Our neighborhood garden builds topsoil for families and our school throws away healthy produce scraps every day.',
      );
      await tester.pump();
      expect(find.text('Saving...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
      expect(find.text('All changes saved'), findsOneWidget);

      final saveStage1Btn = find.text('Save to Project').first;
      await tester.ensureVisible(saveStage1Btn);
      await tester.pumpAndSettle();
      await tester.tap(saveStage1Btn);
      await tester.pumpAndSettle();

      // 3. Open Project Detail -> add a Community Asset in 5-Bucket Asset Map + save Steward Charter
      final projectTitleFinder = find.text('Campus Garden Compost Drive').first;
      await tester.ensureVisible(projectTitleFinder);
      await tester.tap(projectTitleFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.text('5-Bucket Asset Map'));
      await tester.pumpAndSettle();
      expect(find.text('0 / 5 Assets Documented'), findsOneWidget);

      await tester.tap(find.text('Add Community Asset'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Asset / resource name'),
        'School Cafeteria Green Team',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'How this strength supports the project'),
        'Collects fruit and veggie prep scraps daily before lunch rush.',
      );
      await tester.tap(find.text('Save Asset'));
      await tester.pumpAndSettle();

      expect(find.text('1 / 5 Assets Documented'), findsOneWidget);
      expect(find.text('School Cafeteria Green Team'), findsOneWidget);

      await tester.tap(find.text('Overview & Charter'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Community steward name'),
        'Mr. Devon Patel',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Sustainability & handoff plan'),
        'Incoming sophomore Eco Club leads take over Friday bin weighing in May.',
      );
      await tester.ensureVisible(find.text('Save Charter'));
      await tester.tap(find.text('Save Charter'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Advisor / counselor name'),
        'Ms. Priya Rao',
      );
      await tester.ensureVisible(find.text('Save Advisor'));
      await tester.tap(find.text('Save Advisor'));
      await tester.pumpAndSettle();

      // 4. Navigate to Check-Ins and log a Milestone Check-In with listeningPartner & evidenceNote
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
        find.widgetWithText(TextField, 'Community Member / Steward Engaged'),
        'Mr. Devon Patel (Garden Coordinator)',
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
      await tester.enterText(
        find.widgetWithText(TextField, 'Tangible Evidence / Output Produced'),
        '3 laminated visual sorting signs & 32-lb weigh-in tally sheet',
      );
      await tester.tap(find.text('Save Check-In'));
      await tester.pumpAndSettle();

      expect(find.text('Friday Lunch Compost Bin Pilot'), findsOneWidget);
      expect(
        find.textContaining('Mr. Devon Patel (Garden Coordinator)'),
        findsOneWidget,
      );
      expect(
        find.textContaining('3 laminated visual sorting signs'),
        findsOneWidget,
      );

      // 5. Navigate to Artifacts and build deterministic Resume Bullets, Common App Outline & Verified Summary
      await tester.tap(find.text('Artifacts'));
      await tester.pumpAndSettle();
      expect(
        find.text('Stage 3: Career & College Artifacts'),
        findsOneWidget,
      );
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

      await tester.tap(find.text('Common App & Essay'));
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

      await tester.tap(find.text('Verification Packet'));
      await tester.pumpAndSettle();
      expect(find.text('Adult Verification & Sign-Off'), findsOneWidget);
      final buildPacketBtn = find.text('Build Draft from Logs');
      await tester.ensureVisible(buildPacketBtn);
      await tester.tap(buildPacketBtn);
      await tester.pumpAndSettle();
      expect(find.text('Print / Save PDF'), findsOneWidget);
      expect(
        find.textContaining('Educator / Guidance Counselor: Ms. Priya Rao'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Steward: Mr. Devon Patel'),
        findsOneWidget,
      );

      final handoffTab = find.text('Steward Handoff');
      await tester.ensureVisible(handoffTab);
      await tester.tap(handoffTab);
      await tester.pumpAndSettle();
      final buildHandoffBtn = find.text('Build Draft from Logs');
      await tester.ensureVisible(buildHandoffBtn);
      await tester.tap(buildHandoffBtn);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('COMMUNITY STEWARD HANDOFF BRIEF'),
        findsOneWidget,
      );
      expect(find.text('Print / Save PDF'), findsOneWidget);
    },
  );

  testWidgets(
    'Magic-Link Verification Workflow: Request -> Unauthenticated /verify/:token Sign-Off -> Modified Detection',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final appState = AppState()..enterDemoMode();

      await tester.pumpWidget(
        TspApp(appState: appState, initialLocation: '/artifacts'),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Verification Packet'));
      await tester.pumpAndSettle();

      expect(find.text('Adult Verification & Sign-Off'), findsOneWidget);
      expect(find.text('Not Requested'), findsNWidgets(2));

      // Request verification for Community Steward (first Request Verification button)
      await tester.tap(find.text('Request Verification').first);
      await tester.pumpAndSettle();
      expect(find.text('Request Community Steward Verification'), findsOneWidget);

      await tester.tap(find.text('Generate Verification Link'));
      await tester.pumpAndSettle();

      expect(find.text('Pending Sign-Off'), findsOneWidget);
      expect(find.text('Copy Link & Message'), findsOneWidget);
      expect(find.text('Open Email Draft'), findsOneWidget);
      expect(find.text('Preview Verification Page'), findsOneWidget);

      final createdToken = appState.verifications.first.id;
      expect(createdToken.length, 32);

      // Now sign out and open /verify/:token as an unauthenticated Community Steward
      await appState.signOut();
      expect(appState.isSignedIn, isFalse);

      await tester.pumpWidget(
        TspApp(
          key: ValueKey('verify-$createdToken'),
          appState: appState,
          initialLocation: '/verify/$createdToken',
        ),
      );
      await tester.pumpAndSettle();

      // Verify /auth redirect is bypassed and frozen snapshot renders
      expect(find.text('Sign In to TSP Workspace'), findsNothing);
      expect(find.text('Frozen Project Verification Snapshot'), findsOneWidget);
      expect(find.text('Marcus Alvarez'), findsWidgets);
      expect(find.text('24.5 hours'), findsOneWidget);
      expect(find.text('Adult Electronic Sign-Off'), findsOneWidget);

      // Check attestation, enter endorsement note & signature, and submit
      final checkbox = find.textContaining(
        'I confirm that Marcus Alvarez completed the community service work and hours summarized above.',
      );
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Endorsement Note (optional)'),
        'Marcus consistently led Thursday drop-in sessions with patience and professionalism.',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Electronic Signature (Full Name)'),
        'Rosa Ortiz',
      );

      final submitBtn = find.text('Verify & Sign Off');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Verification Confirmed & Recorded'), findsOneWidget);
      expect(find.text('Print / Save PDF'), findsOneWidget);
      expect(find.textContaining('Verified by Rosa Ortiz'), findsOneWidget);
      expect(
        find.textContaining('Marcus consistently led Thursday drop-in sessions'),
        findsOneWidget,
      );

      // Simulate student returning to Verification Packet after logging new hours -> Modified Since Verification warning
      final studentAppState = appState;
      studentAppState.logMilestoneCheckIn(
        MilestoneCheckIn(
          id: 'ci-post-verify',
          userId: studentAppState.currentUser.id,
          projectId: studentAppState.activeProject!.id,
          date: DateTime(2026, 4, 15),
          title: 'Follow-up Peer Workshop',
          hoursLogged: 2.0,
          category: 'Direct Service',
          createdAt: DateTime(2026, 4, 15),
        ),
      );

      // Re-open /artifacts as signed-in preview (without resetting seed verifications)
      // Directly navigate via router or verify state method & UI
      expect(
        studentAppState.verifications.first.isModifiedSinceVerification(
          studentAppState.totalHoursForProject(studentAppState.activeProject!.id),
        ),
        isTrue,
      );
    },
  );
}
