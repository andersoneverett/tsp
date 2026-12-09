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
            'Documented recurring bugs so future club volunteers don’t solve the same issue from scratch.',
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
        title: 'Common App Activity & Reflection Outline',
        commonAppSummary:
            'Co-led library peer tech desk (9 clinics, 28 peers/seniors coached); designed bilingual Chromebook guides via user testing.',
        updatedAt: DateTime(2026, 3, 25),
        content:
            '1. Community Assets Mapped\n'
            '• Built on the Eastside Branch Library teen room and Ms. Ortiz’s existing 3:30 PM homework club with 3 CS Club peers.\n\n'
            '2. Stakeholder Listening\n'
            '• A 9th grader admitted avoiding tech questions in class out of embarrassment, so we shifted from fixing keyboards myself to "No-Stress Peer Tech Lab" pairing.\n\n'
            '3. Action & Pivot\n'
            '• Replaced 20-page manuals with a 1-page bilingual visual quick-card across 9 clinics (24.5 hours, 28 people coached).\n\n'
            '4. Community Continuity & Next Step\n'
            '• Documented recurring Chromebook fixes and trained 2 club sophomores with Ms. Ortiz so the help desk continues next semester.',
      ),
      CareerArtifactDraft(
        id: 'art-marcus-summary',
        userId: uid,
        projectId: 'proj-library-tech',
        type: 'project_summary',
        title: 'Verified High School Service Summary',
        updatedAt: DateTime(2026, 3, 25),
        content:
            'Student: Marcus Alvarez (Class of 2027 • Age 17)\n'
            'Context: High School Graduation Requirement\n'
            'Project: Neighborhood Tech & Homework Help Desk (Eastside Branch Library)\n'
            'Verified Service Hours: 24.5 / 60.0 hrs across 4 timestamped check-ins\n'
            'Milestones:\n'
            '  • Host After-School Tech Drop-In Clinics: 9 / 15 Clinics Hosted\n'
            '  • Coach Peers & Neighbors 1-on-1: 28 / 40 People Helped\n'
            'Completed Concept Playbooks: Asset Mapping, Design Thinking, Stakeholder Listening',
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
