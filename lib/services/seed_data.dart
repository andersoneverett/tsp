import '../models/models.dart';

class SeedData {
  SeedData._();

  static const String demoMemberId = 'member-maya';
  static const String demoSupervisorId = 'sup-jordan';

  static const UserProfile memberProfile = UserProfile(
    id: demoMemberId,
    firstName: 'Maya',
    lastName: 'Chen',
    email: 'maya.chen@tsp-youth.org',
    pronouns: 'she/her',
    role: UserRole.member,
    mfaEnabled: false,
    demographicCompleted: false,
    age: 19,
    phone: '(555) 234-8910',
    cohort: '2025–2026 Youth Civic Cohort',
  );

  static const UserProfile supervisorProfile = UserProfile(
    id: demoSupervisorId,
    firstName: 'Jordan',
    lastName: 'Rivera',
    email: 'j.rivera@eastsidecivic.org',
    pronouns: 'they/them',
    role: UserRole.supervisor,
    mfaEnabled: true,
    demographicCompleted: true,
    demographicSummary: 'Shared for aggregated program evaluation',
    phone: '(555) 890-4421',
    cohort: 'Eastside Cohort Oversight',
  );

  static List<Placement> placements() {
    return [
      Placement(
        id: 'plc-eastside-civic',
        title: 'Youth Civic Engagement & Peer Mentor',
        memberId: demoMemberId,
        memberName: 'Maya Chen',
        supervisorId: demoSupervisorId,
        supervisorName: 'Jordan Rivera',
        partnerOrg: 'Eastside Youth Civic Lab',
        programCohort: '2025–2026 Cohort',
        startDate: DateTime(2025, 9, 15),
        endDate: DateTime(2026, 6, 30),
        status: 'approved',
        issueAreas: const [
          'Civic Engagement',
          'Youth Leadership',
          'Education',
        ],
        mission:
            'Eastside Youth Civic Lab equips high school and young adult leaders (ages 16–24) with tools to research neighborhood priorities, co-design public solutions, and engage local decision-makers.',
        communityBenefit:
            'Expands after-school peer mentoring and participatory budgeting workshops across three Title I neighborhoods, bridging youth voice directly to city council youth boards.',
        expectedOutcomes:
            'Sustained student-led civic clubs at two partner high schools, documented community asset maps, and 85%+ of participating youth advancing to college, apprenticeship, or civic employment.',
        objectives: const [
          ServiceObjective(
            id: 'obj-recruit-mentors',
            title: 'Recruit & Mentor High School Peer Leaders',
            description:
                'Outreach to partner high schools, onboard teen participants, and lead bi-weekly leadership check-ins.',
            metricLabel: 'Youth Leaders Mentored',
            metricDetails: 'Target: 12 active high school peer leaders',
            targetValue: 12,
            cumulativeValue: 9,
          ),
          ServiceObjective(
            id: 'obj-asset-workshops',
            title: 'Facilitate Community Asset-Mapping Workshops',
            description:
                'Co-design and deliver hands-on workshops helping youth identify neighborhood strengths and resource gaps.',
            metricLabel: 'Workshops Facilitated',
            metricDetails: 'Target: 8 workshops with 10+ attendees each',
            targetValue: 8,
            cumulativeValue: 6,
          ),
          ServiceObjective(
            id: 'obj-service-days',
            title: 'Organize Youth-Led Neighborhood Service Days',
            description:
                'Plan logistics, volunteer recruitment, and partner coordination for quarterly community action events.',
            metricLabel: 'Volunteers Mobilized',
            metricDetails: 'Target: 80 unique community & youth volunteers',
            targetValue: 80,
            cumulativeValue: 54,
          ),
        ],
      ),
      Placement(
        id: 'plc-digital-equity',
        title: 'Digital Equity Lab Coordinator',
        memberId: 'member-devon',
        memberName: 'Devon Brooks',
        supervisorId: demoSupervisorId,
        supervisorName: 'Jordan Rivera',
        partnerOrg: 'Metro Youth Tech Hub',
        programCohort: '2025–2026 Cohort',
        startDate: DateTime(2025, 10, 1),
        endDate: DateTime(2026, 6, 30),
        status: 'pending',
        issueAreas: const [
          'Digital Equity',
          'STEM Access',
          'Career Readiness',
        ],
        mission:
            'Metro Youth Tech Hub closes the neighborhood hardware and digital literacy gap by refurbishing devices and offering peer-led tech support clinics.',
        communityBenefit:
            'Provides no-cost laptops, hotspot literacy, and beginner coding labs for teens and seniors in underserved transit corridors.',
        expectedOutcomes:
            '120 refurbished devices distributed with 1-on-1 setup coaching and a self-sustaining teen tech support pipeline.',
        objectives: const [
          ServiceObjective(
            id: 'obj-devices',
            title: 'Refurbish & Distribute Community Devices',
            description:
                'Coordinate hardware intake, diagnostics, and family tech orientation sessions.',
            metricLabel: 'Devices Distributed',
            targetValue: 120,
            cumulativeValue: 48,
          ),
          ServiceObjective(
            id: 'obj-clinics',
            title: 'Host Drop-In Digital Literacy Clinics',
            description:
                'Run weekly open lab hours covering resume formatting, online safety, and cloud tools.',
            metricLabel: 'Clinic Sessions Hosted',
            targetValue: 20,
            cumulativeValue: 9,
          ),
        ],
      ),
      Placement(
        id: 'plc-green-corps',
        title: 'Urban Sustainability & Food Access Fellow',
        memberId: 'member-sofia',
        memberName: 'Sofia Alvarez',
        supervisorId: demoSupervisorId,
        supervisorName: 'Jordan Rivera',
        partnerOrg: 'Harbor Community Gardens',
        programCohort: '2024–2025 Cohort',
        startDate: DateTime(2024, 9, 1),
        endDate: DateTime(2025, 6, 15),
        status: 'completed',
        issueAreas: const [
          'Food Justice',
          'Climate Action',
          'Community Health',
        ],
        mission:
            'Harbor Community Gardens transforms vacant urban lots into youth-managed learning farms supplying neighborhood produce stands.',
        communityBenefit:
            'Delivered over 2,400 lbs of fresh seasonal produce to local pantries while training teens in urban agriculture.',
        expectedOutcomes:
            'Permanent raised-bed infrastructure and a bilingual Youth Garden Ambassadors handbook.',
        objectives: const [
          ServiceObjective(
            id: 'obj-produce',
            title: 'Harvest & Distribute Fresh Produce',
            description:
                'Manage planting schedules and weekly mobile pantry deliveries.',
            metricLabel: 'Pounds Distributed',
            targetValue: 2000,
            cumulativeValue: 2410,
          ),
          ServiceObjective(
            id: 'obj-ambassadors',
            title: 'Train Youth Garden Ambassadors',
            description:
                'Lead Saturday hands-on workshops on composting and soil health.',
            metricLabel: 'Youth Trained',
            targetValue: 25,
            cumulativeValue: 28,
          ),
        ],
      ),
    ];
  }

  static List<TimeLogPeriod> timeLogPeriods() {
    final mar16Entries = <TimeLogEntry>[
      TimeLogEntry(
        date: DateTime(2026, 3, 16),
        placementHours: 6.0,
        projectHours: 1.5,
        note: 'Peer mentor 1-on-1s at Lincoln High',
      ),
      TimeLogEntry(
        date: DateTime(2026, 3, 17),
        placementHours: 5.5,
        trainingHours: 2.0,
        note: 'Completed Civic Leadership Lesson 2',
      ),
      TimeLogEntry(
        date: DateTime(2026, 3, 18),
        placementHours: 6.5,
        fundraisingHours: 1.0,
        note: 'Grant narrative draft for youth mini-grants',
      ),
      TimeLogEntry(
        date: DateTime(2026, 3, 19),
        placementHours: 5.0,
        projectHours: 2.5,
        isLate: true,
        note: 'Transit delay 15m; ran asset-mapping prep',
      ),
      TimeLogEntry(
        date: DateTime(2026, 3, 20),
        placementHours: 6.0,
        serviceDayHours: 2.0,
        note: 'Neighborhood park cleanup logistics walk',
      ),
      TimeLogEntry(date: DateTime(2026, 3, 21), serviceDayHours: 4.5, note: 'Saturday Eastside Spring Service Day'),
      TimeLogEntry(date: DateTime(2026, 3, 22)),
      TimeLogEntry(
        date: DateTime(2026, 3, 23),
        placementHours: 6.5,
        projectHours: 1.5,
        note: 'Workshop deck & youth facilitator rehearsal',
      ),
      TimeLogEntry(
        date: DateTime(2026, 3, 24),
        placementHours: 7.0,
        trainingHours: 0.5,
      ),
      TimeLogEntry(
        date: DateTime(2026, 3, 25),
        placementHours: 6.0,
        projectHours: 2.0,
      ),
      TimeLogEntry(date: DateTime(2026, 3, 26)),
      TimeLogEntry(date: DateTime(2026, 3, 27)),
      TimeLogEntry(date: DateTime(2026, 3, 28)),
      TimeLogEntry(date: DateTime(2026, 3, 29)),
      TimeLogEntry(date: DateTime(2026, 3, 30)),
      TimeLogEntry(date: DateTime(2026, 3, 31)),
    ];

    final mar1Entries = <TimeLogEntry>[
      for (var day = 1; day <= 15; day++)
        TimeLogEntry(
          date: DateTime(2026, 3, day),
          placementHours:
              DateTime(2026, 3, day).weekday <= 5 ? 6.0 : 0.0,
          projectHours:
              DateTime(2026, 3, day).weekday == DateTime.wednesday ? 2.0 : 0.0,
          trainingHours:
              DateTime(2026, 3, day).weekday == DateTime.friday ? 1.0 : 0.0,
          note: DateTime(2026, 3, day).weekday == DateTime.wednesday
              ? 'TSP Cohort Workshop'
              : null,
        ),
    ];

    final devonEntries = <TimeLogEntry>[
      for (var day = 1; day <= 15; day++)
        TimeLogEntry(
          date: DateTime(2026, 3, day),
          placementHours:
              DateTime(2026, 3, day).weekday <= 5 ? 5.5 : 0.0,
          trainingHours:
              DateTime(2026, 3, day).weekday == DateTime.thursday ? 1.5 : 0.0,
        ),
    ];

    return [
      TimeLogPeriod(
        id: 'tl-mar-16-31',
        placementId: 'plc-eastside-civic',
        memberId: demoMemberId,
        memberName: 'Maya Chen',
        supervisorId: demoSupervisorId,
        supervisorName: 'Jordan Rivera',
        positionTitle: 'Youth Civic Engagement & Peer Mentor',
        cohortTrack: '2025–2026 Youth Civic Cohort',
        startDate: DateTime(2026, 3, 16),
        endDate: DateTime(2026, 3, 31),
        slotType: 'Half-Time Youth Fellow (900 Hours)',
        targetCommitmentHours: 900,
        priorSubmittedTotal: 412.5,
        priorPlacementHours: 325.0,
        priorFundraisingHours: 18.0,
        priorProjectHours: 34.5,
        priorServiceDayHours: 16.0,
        priorTrainingHours: 19.0,
        status: 'draft',
        entries: mar16Entries,
      ),
      TimeLogPeriod(
        id: 'tl-mar-01-15',
        placementId: 'plc-eastside-civic',
        memberId: demoMemberId,
        memberName: 'Maya Chen',
        supervisorId: demoSupervisorId,
        supervisorName: 'Jordan Rivera',
        positionTitle: 'Youth Civic Engagement & Peer Mentor',
        cohortTrack: '2025–2026 Youth Civic Cohort',
        startDate: DateTime(2026, 3, 1),
        endDate: DateTime(2026, 3, 15),
        slotType: 'Half-Time Youth Fellow (900 Hours)',
        targetCommitmentHours: 900,
        priorSubmittedTotal: 344.5,
        priorPlacementHours: 265.0,
        priorFundraisingHours: 18.0,
        priorProjectHours: 30.5,
        priorServiceDayHours: 16.0,
        priorTrainingHours: 15.0,
        status: 'submitted',
        entries: mar1Entries,
      ),
      TimeLogPeriod(
        id: 'tl-devon-mar-01-15',
        placementId: 'plc-digital-equity',
        memberId: 'member-devon',
        memberName: 'Devon Brooks',
        supervisorId: demoSupervisorId,
        supervisorName: 'Jordan Rivera',
        positionTitle: 'Digital Equity Lab Coordinator',
        cohortTrack: '2025–2026 Youth Civic Cohort',
        startDate: DateTime(2026, 3, 1),
        endDate: DateTime(2026, 3, 15),
        slotType: 'Half-Time Youth Fellow (900 Hours)',
        targetCommitmentHours: 900,
        priorSubmittedTotal: 298.0,
        priorPlacementHours: 250.0,
        priorFundraisingHours: 6.0,
        priorProjectHours: 22.0,
        priorServiceDayHours: 8.0,
        priorTrainingHours: 12.0,
        status: 'submitted',
        entries: devonEntries,
      ),
    ];
  }

  static List<MonthlyReflection> reflections() {
    return [
      MonthlyReflection(
        id: 'msr-mar-2026',
        placementId: 'plc-eastside-civic',
        memberId: demoMemberId,
        memberName: 'Maya Chen',
        supervisorId: demoSupervisorId,
        periodLabel: 'March 2026',
        status: 'draft',
        objectiveReflections: const [
          ObjectiveReflectionEntry(
            objectiveId: 'obj-recruit-mentors',
            objectiveTitle: 'Recruit & Mentor High School Peer Leaders',
            metricLabel: 'Youth Leaders Mentored',
            targetValue: 12,
            priorCumulative: 7,
            achievedThisPeriod: 2,
            recentActivities:
                'Hosted two lunch-hour info tables at Lincoln High and onboarded 2 sophomores into our peer mentor cohort.',
            plannedNextSteps:
                'Pair new mentees with senior facilitators ahead of April showcase rehearsal.',
            learningNeeds:
                'Looking for quick facilitation scripts to help shy 9th graders speak up in group debriefs.',
          ),
          ObjectiveReflectionEntry(
            objectiveId: 'obj-asset-workshops',
            objectiveTitle: 'Facilitate Community Asset-Mapping Workshops',
            metricLabel: 'Workshops Facilitated',
            targetValue: 8,
            priorCumulative: 5,
            achievedThisPeriod: 1,
            recentActivities:
                'Delivered Workshop #6 with 16 youth mapping safe bike corridors and after-school study spaces.',
            plannedNextSteps:
                'Digitize sticky-note maps into an interactive neighborhood brief for the Youth Council.',
            learningNeeds:
                'Would love coaching on translating youth survey quotes into policy recommendations.',
          ),
          ObjectiveReflectionEntry(
            objectiveId: 'obj-service-days',
            objectiveTitle: 'Organize Youth-Led Neighborhood Service Days',
            metricLabel: 'Volunteers Mobilized',
            targetValue: 80,
            priorCumulative: 38,
            achievedThisPeriod: 16,
            recentActivities:
                'Led Saturday Eastside Spring Service Day with 16 youth volunteers planting native pollinators and repainting 3 library book boxes.',
            plannedNextSteps:
                'Confirm April Earth Month partner site and open QR registration form.',
            learningNeeds: 'Checklist for managing day-of supply budgets.',
          ),
        ],
        actionCommitments: const [
          ActionCommitmentItem(
            id: 'ac-1',
            title: 'Finalize Youth Council slide deck with 3 student speakers',
            objectiveId: 'obj-asset-workshops',
            status: 'in_progress',
            targetWindow: 'By Apr 4',
          ),
          ActionCommitmentItem(
            id: 'ac-2',
            title: 'Send thank-you recap & volunteer hour letters for Mar 21',
            objectiveId: 'obj-service-days',
            status: 'completed',
            targetWindow: 'Mar 24',
          ),
          ActionCommitmentItem(
            id: 'ac-3',
            title: 'Confirm Roosevelt High auditorium permit for Workshop #7',
            objectiveId: 'obj-recruit-mentors',
            status: 'blocked',
            targetWindow: 'Waiting on school admin reply',
          ),
        ],
        volunteerEngagement:
            'Mobilized 16 high school volunteers on March 21 plus 16 workshop participants across Eastside libraries. Two parents joined as site chaperones.',
        communityMembersMobilized: 32,
        partnershipsAndConnections:
            'Strengthened partnership with Eastside Branch Library (offered free meeting room space through June) and Parks & Rec Youth Office.',
        snapshotsOfSuccess:
            'During our March 21 service day, a 10th grader who started the semester quiet led her team of four volunteers through organizing tool checkouts and presenting their mural plan to neighbors.',
        snapshotAttachments: [
          SnapshotAttachment(
            id: 'att-1',
            fileName: 'eastside_service_day_mural.jpg',
            downloadUrl: 'demo://snapshots/member-maya/eastside_service_day_mural.jpg',
            contentType: 'image/jpeg',
            sizeBytes: 1842300,
            uploadedAt: DateTime(2026, 3, 22),
          ),
        ],
        pathways: const FuturePathwaysData(
          goal: 'both',
          fafsaCompleted: true,
          scholarshipApplied: true,
          collegeAppsCount: 3,
          accepted: true,
          financialAidDocsSubmitted: false,
          registrationCompleted: false,
          targetInstitutionOrEmployer: 'State University — Urban Policy & Civic Lab',
          networkingEventsCount: 2,
        ),
        finalComments: '',
      ),
      MonthlyReflection(
        id: 'msr-feb-2026',
        placementId: 'plc-eastside-civic',
        memberId: demoMemberId,
        memberName: 'Maya Chen',
        supervisorId: demoSupervisorId,
        periodLabel: 'February 2026',
        status: 'submitted',
        objectiveReflections: const [
          ObjectiveReflectionEntry(
            objectiveId: 'obj-recruit-mentors',
            objectiveTitle: 'Recruit & Mentor High School Peer Leaders',
            metricLabel: 'Youth Leaders Mentored',
            targetValue: 12,
            priorCumulative: 5,
            achievedThisPeriod: 2,
            recentActivities:
                'Conducted peer mentor check-ins and co-hosted Youth Voice Night.',
            plannedNextSteps:
                'Follow up with prospective sophomores at Lincoln High.',
            learningNeeds: 'Time management tips for balancing school & site hours.',
          ),
          ObjectiveReflectionEntry(
            objectiveId: 'obj-asset-workshops',
            objectiveTitle: 'Facilitate Community Asset-Mapping Workshops',
            metricLabel: 'Workshops Facilitated',
            targetValue: 8,
            priorCumulative: 3,
            achievedThisPeriod: 2,
            recentActivities:
                'Ran Workshops #4 and #5 focused on neighborhood transit access.',
            plannedNextSteps: 'Prepare March workshop materials.',
            learningNeeds: 'None this month.',
          ),
        ],
        actionCommitments: const [
          ActionCommitmentItem(
            id: 'ac-feb-1',
            title: 'Compile February workshop sign-in sheets',
            objectiveId: 'obj-asset-workshops',
            status: 'completed',
            targetWindow: 'Feb 28',
          ),
        ],
        volunteerEngagement:
            'Hosted 22 students at Youth Voice Night with 4 peer co-facilitators.',
        communityMembersMobilized: 22,
        partnershipsAndConnections:
            'Connected with Transit Equity Coalition for youth bus-pass survey.',
        snapshotsOfSuccess:
            'All 4 peer co-facilitators successfully led breakout tables independently for the first time.',
        pathways: const FuturePathwaysData(
          goal: 'both',
          fafsaCompleted: true,
          scholarshipApplied: true,
          collegeAppsCount: 3,
          accepted: false,
          financialAidDocsSubmitted: false,
          registrationCompleted: false,
          targetInstitutionOrEmployer: 'State University — Urban Policy',
          networkingEventsCount: 1,
        ),
        finalComments:
            'Proud of how smooth the two February workshops felt compared to fall!',
        submittedAt: DateTime(2026, 3, 2, 16, 40),
      ),
      MonthlyReflection(
        id: 'msr-devon-feb-2026',
        placementId: 'plc-digital-equity',
        memberId: 'member-devon',
        memberName: 'Devon Brooks',
        supervisorId: demoSupervisorId,
        periodLabel: 'February 2026',
        status: 'submitted',
        objectiveReflections: const [
          ObjectiveReflectionEntry(
            objectiveId: 'obj-devices',
            objectiveTitle: 'Refurbish & Distribute Community Devices',
            metricLabel: 'Devices Distributed',
            targetValue: 120,
            priorCumulative: 30,
            achievedThisPeriod: 18,
            recentActivities:
                'Imaged and quality-tested 18 Chromebooks for Eastside Middle families.',
            plannedNextSteps: 'Schedule March device pickup clinic.',
            learningNeeds: 'Inventory spreadsheet automation.',
          ),
        ],
        actionCommitments: const [
          ActionCommitmentItem(
            id: 'ac-dev-1',
            title: 'Create bilingual quick-start Chromebook cards',
            objectiveId: 'obj-devices',
            status: 'completed',
            targetWindow: 'Feb 25',
          ),
        ],
        volunteerEngagement:
            'Trained 5 teen tech interns to run intake testing.',
        communityMembersMobilized: 18,
        partnershipsAndConnections:
            'Partnered with Eastside Middle School PTA for family outreach.',
        snapshotsOfSuccess:
            'A grandparent attending the Saturday clinic learned how to join her grandchild’s parent-teacher Zoom call from the newly distributed laptop.',
        pathways: const FuturePathwaysData(
          goal: 'employment',
          fafsaCompleted: false,
          scholarshipApplied: false,
          collegeAppsCount: 1,
          accepted: true,
          financialAidDocsSubmitted: false,
          registrationCompleted: false,
          targetInstitutionOrEmployer: 'IT Support Apprenticeship Cohort',
          networkingEventsCount: 2,
        ),
        finalComments: 'Ready for March pickup clinic!',
        submittedAt: DateTime(2026, 3, 3, 11, 15),
      ),
    ];
  }

  static List<LearningModule> learningModules() {
    return const [
      LearningModule(
        id: 'mod-civic-101',
        title: 'Civic Leadership 101: Power, Voice & Public Systems',
        track: 'Civic Leadership',
        durationMinutes: 25,
        isRequired: true,
        badgeTitle: 'Civic Voice Leader',
        description:
            'Understand how local city boards, school districts, and partner nonprofits make funding and policy decisions—and how youth leaders build real influence.',
        lessons: [
          LessonItem(
            id: 'les-civic-1',
            title: 'Mapping Local Decision-Makers',
            durationMinutes: 8,
            summary:
                'Before advocating for change, effective youth leaders identify who holds decision power, who influences them, and which community partners share the goal.',
            keyPoints: [
              'Distinguish between municipal, school board, and nonprofit decision spheres.',
              'Identify 1–2 "inside allies" who can champion youth proposals.',
              'Pair personal lived stories with one concrete, local metric.',
            ],
            appliedPrompt:
                'Who is one local decision-maker connected to your placement’s issue area?',
            quiz: QuizQuestion(
              id: 'q-civic-1',
              question:
                  'What makes a youth proposal most persuasive to a local board or council?',
              options: [
                'Pairing lived youth stories with specific local data and a clear ask',
                'Sharing a generic national petition with no local context',
                'Waiting until the final month of service to reach out',
              ],
              correctIndex: 0,
              explanation:
                  'Decision-makers respond strongly when authentic community stories are paired with specific local facts and an actionable request.',
            ),
            completed: true,
            userReflectionNote:
                'City Youth Commission liaison + Eastside Library Branch Manager.',
          ),
          LessonItem(
            id: 'les-civic-2',
            title: 'Facilitating Inclusive Youth Spaces',
            durationMinutes: 9,
            summary:
                'Great facilitation isn’t talking the loudest—it’s designing agendas where quieter peers, younger teens, and first-time attendees feel safe contributing.',
            keyPoints: [
              'Use "Think–Pair–Share" before opening full-group discussion.',
              'Offer written sticky notes or digital polls alongside spoken comments.',
              'Close every meeting with clear owners and realistic deadlines.',
            ],
            appliedPrompt:
                'Which facilitation technique will you test in your next workshop or team huddle?',
            quiz: QuizQuestion(
              id: 'q-civic-2',
              question:
                  'Why is Think–Pair–Share effective for youth groups ages 14–21?',
              options: [
                'It skips the need for an agenda',
                'It lets participants test ideas in a low-pressure pair before speaking to the whole room',
                'It ensures only the facilitator speaks',
              ],
              correctIndex: 1,
              explanation:
                  'Warming up ideas with one peer lowers social pressure and dramatically raises participation from quieter attendees.',
            ),
            completed: true,
          ),
          LessonItem(
            id: 'les-civic-3',
            title: 'Public Speaking & Storytelling in 90 Seconds',
            durationMinutes: 8,
            summary:
                'Structure a compelling 90-second community story using the Hook → Challenge → Action → Impact arc.',
            keyPoints: [
              'Start with a concrete scene or question rather than a list of titles.',
              'Highlight one measurable win from your placement.',
              'End with what the audience or partner can do next.',
            ],
            appliedPrompt:
                'Draft a 2-sentence hook about why your TSP service objective matters.',
            quiz: QuizQuestion(
              id: 'q-civic-3',
              question:
                  'What is the recommended sequence for a 90-second impact story?',
              options: [
                'Budget → Bylaws → History → Contact Info',
                'Hook → Challenge → Action → Impact & Next Step',
                'Only list raw hours worked',
              ],
              correctIndex: 1,
              explanation:
                  'The Hook → Challenge → Action → Impact arc keeps listeners engaged while connecting service work to tangible outcomes.',
            ),
            completed: false,
          ),
        ],
      ),
      LearningModule(
        id: 'mod-asset-mapping',
        title: 'Community Asset Mapping & Project Sprints',
        track: 'Project Management',
        durationMinutes: 30,
        isRequired: true,
        badgeTitle: 'Community Strategist',
        description:
            'Turn big annual service objectives into manageable two-week sprints, track outputs without burnout, and mobilize neighborhood strengths.',
        lessons: [
          LessonItem(
            id: 'les-pm-1',
            title: 'Strengths-Based Community Asset Mapping',
            durationMinutes: 15,
            summary:
                'Instead of focusing only on deficits, asset mapping inventories neighborhood gathering spaces, trusted mentors, clubs, and local businesses.',
            keyPoints: [
              'Map physical spaces, informal networks, and youth talents.',
              'Co-create the map with residents rather than designing for them.',
              'Use asset maps to find workshop hosts and event sponsors.',
            ],
            appliedPrompt:
                'Name two under-used community assets near your partner site.',
            quiz: QuizQuestion(
              id: 'q-pm-1',
              question:
                  'What distinguishes asset-based community work from deficit-only planning?',
              options: [
                'It ignores community challenges completely',
                'It builds solutions around existing neighborhood strengths, people, and spaces',
                'It requires a multi-million dollar budget',
              ],
              correctIndex: 1,
              explanation:
                  'Asset-based planning honors and leverages the talent, spaces, and trust that already exist in a neighborhood.',
            ),
            completed: true,
          ),
          LessonItem(
            id: 'les-pm-2',
            title: 'Breaking Objectives into Weekly Action Sprints',
            durationMinutes: 15,
            summary:
                'Annual targets can feel overwhelming. Breaking them into 3–5 concrete weekly deliverables keeps momentum visible in your MSR.',
            keyPoints: [
              'Pick 1 milestone per week tied directly to an objective metric.',
              'Flag blockers early in your MSR Action Commitments.',
              'Batch outreach messages and logistics on set focus blocks.',
            ],
            appliedPrompt:
                'What is one small blocker you can surface to your supervisor this week?',
            quiz: QuizQuestion(
              id: 'q-pm-2',
              question:
                  'When an action commitment is blocked by an external partner, what should you do?',
              options: [
                'Wait silently for a month',
                'Mark it as Blocked in your MSR, note what you need, and ask your supervisor or AI Copilot for backup steps',
                'Delete the service objective',
              ],
              correctIndex: 1,
              explanation:
                  'Surfacing blockers early lets your supervisor intervene and keeps your project moving.',
            ),
            completed: false,
          ),
        ],
      ),
      LearningModule(
        id: 'mod-career-pathways',
        title: 'Translating Service into Resumes, FAFSA & Interviews',
        track: 'Career & Pathways',
        durationMinutes: 20,
        isRequired: false,
        badgeTitle: 'Pathways Navigator',
        description:
            'Turn your logged hours, Snapshots of Success, and leadership metrics into standout college essays, scholarship apps, and resume bullet points.',
        lessons: [
          LessonItem(
            id: 'les-car-1',
            title: 'Writing Impact-Driven Resume Bullets',
            durationMinutes: 10,
            summary:
                'Replace passive job descriptions ("Helped with events") with Action Verb + Scope + Quantified Result.',
            keyPoints: [
              'Pull exact counts directly from your approved Service Objectives.',
              'Highlight peer mentoring, budget handling, and stakeholder communication.',
              'Keep bullets to 1–2 crisp lines.',
            ],
            appliedPrompt:
                'Rewrite one of your recent TSP activities using Action Verb + Number + Outcome.',
            quiz: QuizQuestion(
              id: 'q-car-1',
              question: 'Which resume bullet best demonstrates TSP impact?',
              options: [
                'Did community service sometimes on Saturdays',
                'Mobilized 16 youth volunteers and coordinated logistics for a neighborhood service day',
                'Attended meetings at Eastside Youth Civic Lab',
              ],
              correctIndex: 1,
              explanation:
                  'Using a strong verb ("Mobilized") plus concrete numbers makes your leadership unmistakable to employers and admissions teams.',
            ),
            completed: false,
          ),
          LessonItem(
            id: 'les-car-2',
            title: 'FAFSA, Scholarships & Warm Networking',
            durationMinutes: 10,
            summary:
                'Keep financial aid milestones and informational interviews moving steadily throughout your service year.',
            keyPoints: [
              'Submit FAFSA early and track verification requests in your Pathways tracker.',
              'Ask partner org leaders for 15-minute career coffee chats.',
              'Repurpose Snapshots of Success into scholarship short-answer essays.',
            ],
            appliedPrompt:
                'Who is one professional at or near your partner org you could ask for a 15-minute career chat?',
            quiz: QuizQuestion(
              id: 'q-car-2',
              question:
                  'Why does TSP track FAFSA, scholarships, and networking in the Monthly Reflection?',
              options: [
                'To build steady momentum toward your post-service career or college goals each month',
                'To replace your academic transcripts',
                'Only for graduating seniors',
              ],
              correctIndex: 0,
              explanation:
                  'Monthly check-ins break big life transitions into manageable milestones alongside your service term.',
            ),
            completed: false,
          ),
        ],
      ),
      LearningModule(
        id: 'mod-financial-wellness',
        title: 'Living Stipend Budgeting & Credit Foundations',
        track: 'Financial Wellness',
        durationMinutes: 15,
        isRequired: false,
        badgeTitle: 'Financial Builder',
        description:
            'Practical cash-flow habits for young adults managing a service stipend, part-time income, emergency savings, and starter credit.',
        lessons: [
          LessonItem(
            id: 'les-fin-1',
            title: 'Zero-Stress Stipend Cash Flow (50/30/20 Adapted)',
            durationMinutes: 8,
            summary:
                'Map bi-weekly paydays against transit, food, savings goals, and small guilt-free fun money.',
            keyPoints: [
              'Automate even \$15–\$25 per pay period into a separate high-yield savings bucket.',
              'Track recurring subscriptions quarterly.',
            ],
            appliedPrompt: 'What is one 90-day savings target you want to fund?',
            quiz: QuizQuestion(
              id: 'q-fin-1',
              question:
                  'What is the easiest way to build an emergency buffer on a youth stipend?',
              options: [
                'Automate a small, consistent transfer on each payday',
                'Wait until you earn six figures',
                'Keep all cash in a single checking account with no tracking',
              ],
              correctIndex: 0,
              explanation:
                  'Small automatic transfers on payday build momentum without relying on willpower.',
            ),
            completed: true,
          ),
          LessonItem(
            id: 'les-fin-2',
            title: 'Understanding Credit Scores Without Debt Traps',
            durationMinutes: 7,
            summary:
                'Learn how payment history (35%) and utilization under 10–30% shape your credit profile early.',
            keyPoints: [
              'Never carry a balance just to "build credit"—paying in full on time is what counts.',
              'Monitor free annual credit reports for accuracy.',
            ],
            appliedPrompt:
                'What is one credit myth you used to hear that you can now debunk?',
            quiz: QuizQuestion(
              id: 'q-fin-2',
              question: 'Which factor carries the largest weight in a FICO score?',
              options: [
                'Carrying interest debt month to month',
                'On-time payment history',
                'Checking your own score once a month',
              ],
              correctIndex: 1,
              explanation:
                  'On-time payment history accounts for ~35% of your score, and paying your statement in full avoids interest charges.',
            ),
            completed: true,
          ),
        ],
      ),
    ];
  }

  static List<CohortAnnouncement> announcements() {
    return [
      CohortAnnouncement(
        id: 'ann-1',
        title: 'Spring Youth Civic Showcase — Speaker Slots Open',
        category: 'Event Spotlight',
        summary:
            'Present your community asset maps or Snapshots of Success at the May 14 regional showcase. Submit your 3-bullet pitch by April 10.',
        fullBody:
            'We are inviting 8 TSP members from the 2025–2026 cohort to share a 4-minute lightning talk at the Spring Youth Civic Showcase on May 14 at City Hall Atrium.\n\nWhat you get:\n• Coaching session with our storytelling team\n• Certificate & featured highlight for college/job portfolios\n• Refreshments and transit vouchers for all attendees and guest family members.\n\nUse the AI Reflection Copilot to polish your 90-second hook before applying!',
        author: 'TSP Program Team',
        publishedAt: DateTime(2026, 3, 24),
        isPinned: true,
      ),
      CohortAnnouncement(
        id: 'ann-2',
        title: 'March Time Logs & MSR Submission Window',
        category: 'Deadline',
        summary:
            'Period 2 (Mar 16–31) time logs and March Monthly Reflections are due by April 2 at 5:00 PM for supervisor sign-off.',
        fullBody:
            'Friendly reminder: make sure any completed E-Learning modules are synced to your Training & E-Learning hours before hitting Submit.\n\nNeed a quick start on your March MSR? Open the Gemini AI Copilot from any reflection step to turn your bullet notes into a clear draft while preserving your own voice.',
        author: 'Cohort Operations',
        publishedAt: DateTime(2026, 3, 22),
        isPinned: true,
      ),
      CohortAnnouncement(
        id: 'ann-3',
        title: 'FAFSA & Summer Opportunity Advising Drop-Ins',
        category: 'Pathways',
        summary:
            'Virtual 1-on-1 financial aid & resume reviews available every Wednesday 3–6 PM with Pathways Advisors.',
        fullBody:
            'Whether you are submitting FAFSA verification documents, polishing a summer internship resume, or comparing trade apprenticeship offers, drop into our Wednesday virtual office hours.\n\nUpdate your Future Pathways tracker inside the March MSR so your supervisor knows how to back you up!',
        author: 'Career & College Team',
        publishedAt: DateTime(2026, 3, 18),
      ),
      CohortAnnouncement(
        id: 'ann-4',
        title: 'Cohort Shout-Out: 54 Volunteers Mobilized!',
        category: 'Community Win',
        summary:
            'Eastside Youth Civic Lab & Harbor Community Gardens teams hit major neighborhood service milestones this month.',
        fullBody:
            'Huge congratulations to everyone who braved Saturday rain to finish mural prep, library book boxes, and raised-bed composting! Upload your favorite photo to Snapshots of Success in your MSR.',
        author: 'Jordan Rivera',
        publishedAt: DateTime(2026, 3, 15),
      ),
    ];
  }
}
