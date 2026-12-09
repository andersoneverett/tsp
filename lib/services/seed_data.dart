import '../models/models.dart';

enum DemoPersona { highSchool, bridgeYear }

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

  static DemoSeedBundle bundleFor(DemoPersona persona) {
    switch (persona) {
      case DemoPersona.bridgeYear:
        return _bridgeYearBundle();
      case DemoPersona.highSchool:
        return _highSchoolBundle();
    }
  }

  static DemoSeedBundle _highSchoolBundle() {
    const uid = 'youth-marcus-17';
    const profile = UserProfile(
      id: uid,
      firstName: 'Marcus',
      lastName: 'Alvarez',
      email: 'marcus.alvarez@tsp-demo.org',
      pronouns: 'he/him',
      age: 17,
      serviceTrack: 'High School Service-Learning',
      targetTransitionYear: '2027',
      careerCollegeGoals:
          'B.S. in Computer Science & Civic Tech — Public University',
      mfaEnabled: false,
      offlinePersistenceEnabled: false,
      demographicCompleted: false,
    );

    final projects = [
      ServiceProject(
        id: 'proj-library-tech',
        userId: uid,
        title: 'Neighborhood Tech & Homework Help Desk',
        communityNeed:
            '9th-grade peers and older neighbors at the Eastside Branch Library struggle with school Chromebook setup, PDF submissions, and safe password/MFA basics.',
        partnerOrg: 'Eastside Branch Library',
        serviceTrack: 'High School Service-Learning',
        startDate: DateTime(2026, 1, 15),
        endDate: DateTime(2026, 6, 10),
        targetHours: 60,
        status: 'active',
        issueAreas: const ['Digital Equity', 'Peer Tutoring', 'Youth Access'],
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
        conceptResponses: const {
          'asset_mapping': {
            'spaces':
                'Eastside Branch Library teen study room (free Wi-Fi + printer access every Tuesday/Thursday).',
            'allies':
                'Youth Services Librarian (Ms. Ortiz) and 3 members of our high school Computer Science Club.',
            'leverage':
                'Set up our help table right beside the library’s existing 3:30 PM homework club so students already visiting can drop in.',
          },
          'design_thinking': {
            'problem_frame':
                'First-time Chromebook users get overwhelmed by 20-page manuals when they only need 3 quick fixes (Wi-Fi, school portal login, and PDF export).',
            'prototype':
                'Tested a laminated 1-page visual quick-start card in English and Spanish with QR links to 45-second walkthroughs.',
            'iteration':
                'After watching 4 students skip the QR code, enlarged the screenshots and put the portal shortcut directly on step 1.',
          },
          'stakeholder_listening': {
            'who': '6 freshman classmates and 2 neighborhood grandparents.',
            'insight':
                'Several students said they avoided asking tech questions in class because they felt embarrassed falling behind.',
            'response':
                'Changed our table sign from "Tech Repair" to "No-Stress Peer Tech Lab" and started every session with a 2-minute check-in.',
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
        stakeholderInsight:
            'Two 9th graders asked for tips on organizing Google Drive folders before midterms.',
        impactReflection:
            'Explaining folder shortcuts patiently reinforced how breaking tech steps down builds real confidence for peers.',
        nextStep: 'Add a 3-bullet "Drive Cleanup" box to our handout card.',
        attachments: [
          CheckInAttachment(
            id: 'att-marcus-1',
            fileName: 'bilingual_tech_card_v2.pdf',
            downloadUrl: 'demo://snapshots/youth-marcus-17/bilingual_tech_card_v2.pdf',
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
        stakeholderInsight:
            'Freshmen didn’t want a lecture—they wanted quick 5-minute pairing at a side table.',
        impactReflection:
            'Learned to step back and let peers click through solutions themselves instead of taking over their keyboard.',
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
        stakeholderInsight:
            'Librarian Ms. Ortiz flagged that older adults also ask for help resetting library e-book logins.',
        impactReflection:
            'Practiced turning technical jargon into plain visual guides.',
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
        stakeholderInsight:
            'Most common blockers were forgotten password resets and PDF export formatting.',
        impactReflection:
            'Documented recurring bugs so future volunteers don’t solve the same issue from scratch.',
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
            '• Designed bilingual (English/Spanish) visual Chromebook quick-start guides using Design Thinking iterations based on user feedback.\n'
            '• Collaborated with school CS Club peers and library staff to embed drop-in support directly inside existing homework hours.',
      ),
      CareerArtifactDraft(
        id: 'art-marcus-essay',
        userId: uid,
        projectId: 'proj-library-tech',
        type: 'college_essay',
        title: 'Common App Activity & Supplemental Narrative',
        commonAppSummary:
            'Co-led library peer tech desk (9 clinics, 28 peers/seniors coached); designed bilingual Chromebook guides via user testing.',
        updatedAt: DateTime(2026, 3, 25),
        content:
            'During my first week staffing the homework help table at Eastside Branch Library, I kept grabbing keyboards to fix broken Wi-Fi settings faster. '
            'That habit stopped the afternoon a 9th grader admitted she avoided raising her hand in computer class because she felt embarrassed watching someone else type for her.\n\n'
            'Stepping back changed everything. Using Stakeholder Listening and fast Design Thinking prototypes, I replaced 20-page manuals with a 1-page visual card and sat beside peers while they solved their own logins. '
            'Across 9 clinics and 28 neighbors coached, I learned that great technology isn’t just cleaner code—it is building tools that hand confidence back to the user.',
      ),
      CareerArtifactDraft(
        id: 'art-marcus-summary',
        userId: uid,
        projectId: 'proj-library-tech',
        type: 'project_summary',
        title: 'Verified Civic Portfolio Summary',
        updatedAt: DateTime(2026, 3, 25),
        content:
            'Participant: Marcus Alvarez (Age 17 • High School Service-Learning • Class of 2027)\n'
            'Project: Neighborhood Tech & Homework Help Desk (Eastside Branch Library)\n'
            'Logged Service Hours: 24.5 / 60.0 hrs across 4 timestamped check-ins\n'
            'Milestones:\n'
            '  - Host After-School Tech Drop-In Clinics: 9 / 15\n'
            '  - Coach Peers & Neighbors 1-on-1: 28 / 40\n'
            'Applied Concept Cards: Asset Mapping, Design Thinking, Stakeholder Listening',
      ),
    ];

    return DemoSeedBundle(
      profile: profile,
      projects: projects,
      checkIns: checkIns,
      artifacts: artifacts,
    );
  }

  static DemoSeedBundle _bridgeYearBundle() {
    const uid = 'youth-maya-19';
    const profile = UserProfile(
      id: uid,
      firstName: 'Maya',
      lastName: 'Chen',
      email: 'maya.chen@tsp-demo.org',
      pronouns: 'she/her',
      age: 19,
      serviceTrack: 'Bridge / Gap Year',
      targetTransitionYear: '2026',
      careerCollegeGoals:
          'Urban Policy & Civic Leadership — B.A. + Paid Civic Fellowship',
      mfaEnabled: false,
      offlinePersistenceEnabled: false,
      demographicCompleted: false,
    );

    final projects = [
      ServiceProject(
        id: 'proj-eastside-civic',
        userId: uid,
        title: 'Youth Civic Engagement & Peer Mentoring',
        communityNeed:
            'Local high schoolers want safe neighborhood transit corridors and after-school study spaces, yet rarely have structured channels to turn student ideas into public proposals.',
        partnerOrg: 'Eastside Youth Civic Lab',
        serviceTrack: 'Bridge / Gap Year',
        startDate: DateTime(2025, 9, 15),
        endDate: DateTime(2026, 6, 30),
        targetHours: 450,
        status: 'active',
        issueAreas: const ['Civic Engagement', 'Youth Leadership', 'Transit Equity'],
        milestones: const [
          ProjectMilestone(
            id: 'ms-mentors',
            title: 'Recruit & Mentor High School Peer Leaders',
            metricLabel: 'Leaders Mentored',
            targetCount: 12,
            currentCount: 9,
          ),
          ProjectMilestone(
            id: 'ms-workshops',
            title: 'Facilitate Community Asset-Mapping Workshops',
            metricLabel: 'Workshops Led',
            targetCount: 8,
            currentCount: 6,
          ),
          ProjectMilestone(
            id: 'ms-volunteers',
            title: 'Mobilize Youth Volunteers on Service Days',
            metricLabel: 'Volunteers Mobilized',
            targetCount: 80,
            currentCount: 54,
          ),
        ],
        conceptResponses: const {
          'asset_mapping': {
            'spaces':
                'Eastside Branch Library meeting rooms (free through June) and Lincoln High student commons.',
            'allies':
                'Lincoln High Civic Club officers, Parks & Rec Youth Office, and 2 parent chaperones.',
            'leverage':
                'Paired our Saturday service days with existing library book-box routes so volunteers could walk between sites.',
          },
          'design_thinking': {
            'problem_frame':
                'Shy 9th and 10th graders drop out of civic clubs after one meeting when sessions feel like adult board meetings.',
            'prototype':
                'Replaced formal Q&A with a 5-minute Think–Pair–Share warm-up and giant floor neighborhood maps.',
            'iteration':
                'Added colored dot stickers so quieter students could vote on neighborhood priorities before speaking aloud.',
          },
          'stakeholder_listening': {
            'who': '16 high schoolers at Workshop #6 and 4 neighborhood commuters.',
            'insight':
                'Students highlighted dark bus stops near the park—an issue adult planners had missed.',
            'response':
                'Elevated bus-stop lighting into our top recommendation slide for the Youth Commission brief.',
          },
          'impact_reflection': {
            'outcome':
                'Mentored 9 peer leaders, facilitated 6 workshops, and mobilized 54 youth volunteers across Eastside.',
            'skills':
                'Participatory workshop facilitation, coalition outreach, and data storytelling.',
            'growth':
                'Learned to step back and coach younger peers into owning public presentations.',
          },
        },
        updatedAt: DateTime(2026, 3, 25, 16, 30),
      ),
    ];

    final checkIns = [
      MilestoneCheckIn(
        id: 'ci-maya-4',
        userId: uid,
        projectId: 'proj-eastside-civic',
        date: DateTime(2026, 3, 22),
        title: 'Eastside Spring Service Day & Mural Prep',
        hoursLogged: 8.5,
        category: 'Direct Service',
        milestoneId: 'ms-volunteers',
        milestoneDelta: 16,
        stakeholderInsight:
            'A 10th grader who started the semester quiet led her team of 4 through tool checkouts and presented their mural plan.',
        impactReflection:
            'Watching a newer peer lead neighbors showed how structured prep huddles pay off.',
        nextStep: 'Send volunteer hour thank-you letters and prep Workshop #7.',
        attachments: [
          CheckInAttachment(
            id: 'att-maya-1',
            fileName: 'eastside_service_day_mural.jpg',
            downloadUrl: 'demo://snapshots/youth-maya-19/eastside_service_day_mural.jpg',
            contentType: 'image/jpeg',
            sizeBytes: 1842300,
            uploadedAt: DateTime(2026, 3, 22),
          ),
        ],
        createdAt: DateTime(2026, 3, 22, 17, 00),
      ),
      MilestoneCheckIn(
        id: 'ci-maya-3',
        userId: uid,
        projectId: 'proj-eastside-civic',
        date: DateTime(2026, 3, 18),
        title: 'Workshop #6: Safe Transit & Study Spaces Mapping',
        hoursLogged: 7.5,
        category: 'Listening & Reflection',
        milestoneId: 'ms-workshops',
        milestoneDelta: 1,
        stakeholderInsight:
            '16 youth mapped unsafe evening bus stops and identified library study hours as top priority.',
        impactReflection:
            'Think–Pair–Share doubled participation from 9th-grade attendees.',
        nextStep: 'Digitize sticky-note maps into Youth Commission slide deck.',
        createdAt: DateTime(2026, 3, 18, 18, 15),
      ),
      MilestoneCheckIn(
        id: 'ci-maya-2',
        userId: uid,
        projectId: 'proj-eastside-civic',
        date: DateTime(2026, 3, 11),
        title: 'Lincoln High Peer Mentor Onboarding',
        hoursLogged: 10.0,
        category: 'Planning & Outreach',
        milestoneId: 'ms-mentors',
        milestoneDelta: 2,
        stakeholderInsight:
            'Sophomores requested 15-minute rehearsal scripts before leading breakout tables.',
        impactReflection:
            'Built reusable facilitation cards that saved 30 minutes of prep.',
        nextStep: 'Confirm Roosevelt High room request.',
        createdAt: DateTime(2026, 3, 11, 16, 40),
      ),
      MilestoneCheckIn(
        id: 'ci-maya-1',
        userId: uid,
        projectId: 'proj-eastside-civic',
        date: DateTime(2026, 3, 3),
        title: 'February–Early March Civic Lab Hours & Debrief',
        hoursLogged: 12.0,
        category: 'Direct Service',
        milestoneId: 'ms-volunteers',
        milestoneDelta: 14,
        stakeholderInsight:
            'Transit Equity Coalition offered data templates for our youth bus-pass survey.',
        impactReflection:
            'Connected local partner data with youth stories.',
        nextStep: 'Schedule March 22 park cleanup logistics walk.',
        createdAt: DateTime(2026, 3, 3, 17, 10),
      ),
    ];

    final artifacts = [
      CareerArtifactDraft(
        id: 'art-maya-resume',
        userId: uid,
        projectId: 'proj-eastside-civic',
        type: 'resume_bullets',
        title: 'Service-to-Career Resume Bullets',
        updatedAt: DateTime(2026, 3, 25),
        content:
            '• Mentored 9 high school peer leaders during Bridge Year at Eastside Youth Civic Lab, coaching co-facilitators on public speaking and meeting design.\n'
            '• Facilitated 6 participatory asset-mapping workshops engaging youth in documenting neighborhood transit safety and study-space gaps.\n'
            '• Mobilized 54 youth and neighborhood volunteers across community service days, securing free branch library meeting space.',
      ),
      CareerArtifactDraft(
        id: 'art-maya-essay',
        userId: uid,
        projectId: 'proj-eastside-civic',
        type: 'college_essay',
        title: 'Common App Activity & Supplemental Narrative',
        commonAppSummary:
            'Bridge Year mentor: coached 9 teen leaders, led 6 civic asset-mapping workshops, and mobilized 54 youth volunteers on service days.',
        updatedAt: DateTime(2026, 3, 25),
        content:
            'During my Bridge Year at Eastside Youth Civic Lab, I learned that civic leadership rarely begins at a podium—it begins on a library floor covered in sticky notes. '
            'When we replaced formal speeches with Think–Pair–Share warm-ups and neighborhood asset maps, a 10th grader who barely spoke in January stepped up on March 22 to coordinate four volunteers and pitch her mural plan to neighbors.\n\n'
            'Across 6 workshops, 9 mentored peer leaders, and 54 mobilized volunteers, Stakeholder Listening taught me how to convert youth insight into policy proposals—the exact lens I want to bring to Urban Policy.',
      ),
      CareerArtifactDraft(
        id: 'art-maya-summary',
        userId: uid,
        projectId: 'proj-eastside-civic',
        type: 'project_summary',
        title: 'Verified Civic Portfolio Summary',
        updatedAt: DateTime(2026, 3, 25),
        content:
            'Participant: Maya Chen (Age 19 • Bridge / Gap Year • Transition 2026)\n'
            'Project: Youth Civic Engagement & Peer Mentoring (Eastside Youth Civic Lab)\n'
            'Logged Service Hours (Recent Check-Ins): 38.0 / 450.0 hrs goal\n'
            'Milestones:\n'
            '  - Recruit & Mentor High School Peer Leaders: 9 / 12\n'
            '  - Facilitate Community Asset-Mapping Workshops: 6 / 8\n'
            '  - Mobilize Youth Volunteers on Service Days: 54 / 80\n'
            'Applied Concept Cards: Asset Mapping, Design Thinking, Stakeholder Listening, Impact Reflection',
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
