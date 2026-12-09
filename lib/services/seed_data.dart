import '../models/models.dart';

class DemoSeedBundle {
  final UserProfile profile;
  final List<ServiceProject> projects;
  final List<MilestoneCheckIn> checkIns;
  final List<CareerArtifactDraft> artifacts;

  const DemoSeedBundle({
    required this.profile,
    required this.projects,
    required this.checkIns,
    required this.artifacts,
  });
}

class SeedData {
  SeedData._();

  static DemoSeedBundle highSchoolSample() {
    const uid = 'hs-marcus-17';
    const profile = UserProfile(
      id: uid,
      firstName: 'Marcus',
      lastName: 'Alvarez',
      email: 'marcus.alvarez@tsp-demo.org',
      pronouns: 'he/him',
      age: 17,
      serviceTrack: 'High School Graduation Requirement',
      targetTransitionYear: '2027',
      careerCollegeGoals:
          'B.S. in Computer Science & Civic Tech — Public University',
      mfaEnabled: false,
      demographicCompleted: false,
    );

    final projects = [
      ServiceProject(
        id: 'proj-library-tech',
        userId: uid,
        title: 'Neighborhood Tech & Homework Help Desk',
        communityNeed:
            '9th-grade peers and older neighbors at the Eastside Branch Library struggle with school Chromebook setup, PDF submissions, and safe password basics.',
        partnerOrg: 'Eastside Branch Library',
        serviceTrack: 'High School Graduation Requirement',
        startDate: DateTime(2026, 1, 15),
        endDate: DateTime(2026, 6, 10),
        targetHours: 60,
        status: 'active',
        issueAreas: const ['Digital Equity', 'Peer Tutoring', 'School Readiness'],
        milestones: const [
          ProjectMilestone(
            id: 'ms-clinics',
            title: 'Host After-School Tech Drop-In Clinics',
            metricLabel: 'Clinics Hosted',
            targetCount: 15,
            currentCount: 9,
          ),
          ProjectMilestone(
            id: 'ms-neighbors',
            title: 'Coach Peers & Neighbors 1-on-1',
            metricLabel: 'People Helped',
            targetCount: 40,
            currentCount: 28,
          ),
        ],
        mappedAssets: const [
          CommunityAsset(
            id: 'asset-1',
            name: 'Mr. DeLuca (AP CS Teacher) & Bilingual Senior Tutors',
            bucket: 'Individuals',
            strengthNote:
                'Reviews Chromebook troubleshooting guides and mentors 9th-grade volunteers.',
          ),
          CommunityAsset(
            id: 'asset-2',
            name: 'Oakridge High School Computer Science Club',
            bucket: 'Associations',
            strengthNote:
                'Provides rotating sophomore and junior volunteers for Tuesday/Thursday shifts.',
          ),
          CommunityAsset(
            id: 'asset-3',
            name: 'Eastside Branch Library Youth Services',
            bucket: 'Institutions',
            strengthNote:
                'Coordinates the 3:30 PM homework club and promotes drop-in hours to families.',
          ),
          CommunityAsset(
            id: 'asset-4',
            name: 'Eastside Library Teen Study Room & Printers',
            bucket: 'Physical Spaces',
            strengthNote:
                'Free high-speed Wi-Fi, 6 power outlets, and free color printing for tip cards.',
          ),
          CommunityAsset(
            id: 'asset-5',
            name: 'Corner Copy & Print Shop',
            bucket: 'Local Economy',
            strengthNote:
                'Donates discounted lamination for bilingual quick-start reference cards.',
          ),
        ],
        stewardName: 'Ms. Rosa Ortiz',
        stewardRole: 'Youth Services Librarian',
        stewardOrg: 'Eastside Branch Library',
        stewardEmail: 'r.ortiz@eastsidelib.org',
        handoffPlan:
            'CS Club sophomores co-lead Thursday shifts starting May, laminated bilingual troubleshooting binder stays at the library reference desk, and Ms. Ortiz owns scheduling for Fall 2026.',
        handoffCompleted: false,
        advisorName: 'Ms. Elena Vance',
        advisorRole: 'Guidance Counselor',
        advisorEmail: 'evance@oakridgehs.edu',
        conceptResponses: const {
          ConceptCardCatalog.stage1Foundation: {
            'quick_check_passed': 'true',
            'motivation':
                'As a bilingual student who learned Linux/Chromebook setup by trial and error, I wanted younger classmates to get quick help without feeling intimidated.',
            'abcd_shift':
                'Instead of treating Eastside as lacking tech talent, I mapped the library study room, Ms. Ortiz’s homework hour, and CS Club teammates already in place.',
            'growth_goal':
                'Practice patient listening—sitting beside peers so they click through fixes themselves.',
          },
          ConceptCardCatalog.stage2Assets: {
            'quick_check_passed': 'true',
            'mobilize_plan':
                'Embedded our 2-person help table right next to the 3:30 PM library homework club using CS Club volunteers and discounted laminated print cards.',
            'connector_outreach':
                'Partnered first with Ms. Ortiz (Youth Services Librarian) and CS Club officers to set a rotating Tuesday/Thursday schedule.',
            'shared_benefit':
                'Library sees stronger teen engagement while CS Club freshmen gain mentoring experience before taking over next year.',
          },
          ConceptCardCatalog.stage3Charter: {
            'quick_check_passed': 'true',
            'problem_statement':
                '9th graders and library patrons lose homework time to 3 recurring Chromebook blockers, which our CS Club + Eastside Library partnership solves with 1-on-1 pairing.',
            'team_norms':
                'Two-person shifts, never grab a student’s keyboard without asking, log every session quote within 24 hours.',
            'partner_plan':
                'Biweekly 10-minute check-in with Ms. Ortiz at the reference desk and monthly hours review with Ms. Vance.',
          },
        },
        updatedAt: DateTime(2026, 3, 25, 17, 15),
      ),
    ];

    final checkIns = [
      MilestoneCheckIn(
        id: 'ci-marcus-4',
        userId: uid,
        projectId: 'proj-library-tech',
        date: DateTime(2026, 3, 24),
        title: 'Thursday Drop-In Clinic & Spanish Quick-Cards Test',
        hoursLogged: 4.5,
        category: 'Direct Service',
        milestoneId: 'ms-neighbors',
        milestoneDelta: 6,
        listeningPartner: '9th-grade homework club students (Eastside Library)',
        stakeholderInsight:
            'Two 9th graders asked for tips on organizing Google Drive folders before midterms.',
        impactReflection:
            'Explaining folder shortcuts patiently reinforced how breaking tech steps down builds real confidence for peers.',
        evidenceNote:
            'Printed 25 laminated bilingual tip cards (v2); 6 students organized Drive folders.',
        nextStep: 'Add a 3-bullet "Drive Cleanup" box to our handout card.',
        attachments: [
          CheckInAttachment(
            id: 'att-marcus-1',
            fileName: 'bilingual_tech_card_v2.pdf',
            downloadUrl: 'demo://attachments/hs-marcus-17/bilingual_tech_card_v2.pdf',
            contentType: 'application/pdf',
            sizeBytes: 412000,
            uploadedAt: DateTime(2026, 3, 24),
          ),
        ],
        createdAt: DateTime(2026, 3, 24, 17, 30),
      ),
      MilestoneCheckIn(
        id: 'ci-marcus-3',
        userId: uid,
        projectId: 'proj-library-tech',
        date: DateTime(2026, 3, 19),
        title: 'Listening Huddle with Homework Club Teens',
        hoursLogged: 3.5,
        category: 'Listening & Reflection',
        milestoneId: 'ms-clinics',
        milestoneDelta: 1,
        listeningPartner: 'Ms. Rosa Ortiz & 6 freshman library regulars',
        stakeholderInsight:
            'Freshmen didn’t want a lecture—they wanted quick 5-minute pairing at a side table.',
        impactReflection:
            'Learned to step back and let peers click through solutions themselves instead of taking over their keyboard.',
        evidenceNote:
            'Co-designed "No-Stress Peer Tech Lab" signage and 5-minute table script with Ms. Ortiz.',
        nextStep: 'Train 2 club sophomores to co-host next Tuesday.',
        createdAt: DateTime(2026, 3, 19, 16, 45),
      ),
      MilestoneCheckIn(
        id: 'ci-marcus-2',
        userId: uid,
        projectId: 'proj-library-tech',
        date: DateTime(2026, 3, 12),
        title: 'Designed & Printed Visual Troubleshooting Prototype',
        hoursLogged: 6.0,
        category: 'Planning & Outreach',
        milestoneId: 'ms-clinics',
        milestoneDelta: 2,
        listeningPartner: 'Ms. Rosa Ortiz (Youth Services Librarian)',
        stakeholderInsight:
            'Librarian Ms. Ortiz flagged that older adults also ask for help resetting library e-book logins.',
        impactReflection:
            'Practiced turning technical jargon into plain visual guides.',
        evidenceNote: '1-page English/Spanish visual prototype PDF tested with 4 students.',
        nextStep: 'Pilot cards at Thursday drop-in.',
        createdAt: DateTime(2026, 3, 12, 18, 00),
      ),
      MilestoneCheckIn(
        id: 'ci-marcus-1',
        userId: uid,
        projectId: 'proj-library-tech',
        date: DateTime(2026, 3, 5),
        title: 'February–Early March Clinics Rollup & Onboarding',
        hoursLogged: 10.5,
        category: 'Direct Service',
        milestoneId: 'ms-neighbors',
        milestoneDelta: 12,
        listeningPartner: 'Oakridge CS Club sophomores & branch patrons',
        stakeholderInsight:
            'Most common blockers were forgotten password resets and PDF export formatting.',
        impactReflection:
            'Documented recurring bugs so future club volunteers don’t solve the same issue from scratch.',
        evidenceNote: 'Shared club runbook + recurring FAQ log handed to club officers.',
        nextStep: 'Draft visual quick-start card.',
        createdAt: DateTime(2026, 3, 5, 17, 00),
      ),
    ];

    final artifacts = [
      CareerArtifactDraft(
        id: 'art-marcus-resume',
        userId: uid,
        projectId: 'proj-library-tech',
        type: 'resume_bullets',
        title: 'Service-to-Career Resume Bullets',
        updatedAt: DateTime(2026, 3, 25),
        content:
            '• Founded and staffed 9 after-school peer tech clinics at Eastside Branch Library, coaching 28 students and neighbors across 24.5 service-learning hours.\n'
            '• Mapped 5 neighborhood assets across CS Club, Corner Copy & Print, and library staff to deploy bilingual Chromebook visual guides.\n'
            '• Built sustainability handoff charter with Youth Services Librarian Ms. Rosa Ortiz, onboarding 2 club sophomores to sustain fall sessions.',
      ),
      CareerArtifactDraft(
        id: 'art-marcus-essay',
        userId: uid,
        projectId: 'proj-library-tech',
        type: 'college_essay',
        title: 'Common App Activity & Reflection Outline',
        commonAppSummary:
            'Co-led library peer tech desk (9 clinics, 28 peers/seniors coached); mapped 5 local assets & built steward handoff.',
        updatedAt: DateTime(2026, 3, 25),
        content:
            '1. Community Assets Mapped\n'
            '• Mapped 5 neighborhood assets—Eastside Library teen study room, Ms. Ortiz’s homework hour, CS Club volunteers, Mr. DeLuca, and Corner Copy & Print.\n\n'
            '2. Stakeholder Listening\n'
            '• Freshmen told us they skipped lectures out of embarrassment, so Ms. Ortiz and I co-designed a 5-minute "No-Stress Peer Tech Lab" pairing table.\n\n'
            '3. Action & Pivot\n'
            '• Replaced 20-page manuals with laminated bilingual visual cards across 9 clinics (24.5 hours, 28 people coached).\n\n'
            '4. Community Continuity & Next Step\n'
            '• Documented the club runbook and onboarded 2 CS Club sophomores with Steward Ms. Ortiz so clinics continue after graduation.',
      ),
      CareerArtifactDraft(
        id: 'art-marcus-summary',
        userId: uid,
        projectId: 'proj-library-tech',
        type: 'project_summary',
        title: 'Verified High School Service Summary',
        updatedAt: DateTime(2026, 3, 25),
        content:
            'VERIFIED HIGH SCHOOL SERVICE-LEARNING SUMMARY\n'
            'Student: Marcus Alvarez (Class of 2027 • Age 17)\n'
            'Context: High School Graduation Requirement\n'
            'Project: Neighborhood Tech & Homework Help Desk (Eastside Branch Library)\n'
            'Verified Hours Logged: 24.5 / 60 hrs across 4 timestamped check-ins\n'
            '5-Bucket Community Assets Documented: 5 / 5\n'
            'Community Steward: Ms. Rosa Ortiz (Youth Services Librarian, Eastside Branch Library)\n'
            'Guidance Counselor / Advisor: Ms. Elena Vance (Guidance Counselor)',
      ),
    ];

    return DemoSeedBundle(
      profile: profile,
      projects: projects,
      checkIns: checkIns,
      artifacts: artifacts,
    );
  }
}
