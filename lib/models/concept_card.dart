class ConceptPrompt {
  final String key;
  final String label;
  final String hint;

  const ConceptPrompt({
    required this.key,
    required this.label,
    required this.hint,
  });
}

class QuickCheckOption {
  final String id;
  final String label;
  final String feedback;
  final bool isCorrect;

  const QuickCheckOption({
    required this.id,
    required this.label,
    required this.feedback,
    required this.isCorrect,
  });
}

class QuickCheckScenario {
  final String question;
  final List<QuickCheckOption> options;

  const QuickCheckScenario({
    required this.question,
    required this.options,
  });
}

class ConceptCardDefinition {
  final String id;
  final int stageNumber;
  final String stage;
  final String moduleBadge;
  final String title;
  final String readTime;
  final String tagline;
  final String explainer;
  final QuickCheckScenario quickCheck;
  final List<ConceptPrompt> prompts;

  const ConceptCardDefinition({
    required this.id,
    required this.stageNumber,
    required this.stage,
    required this.moduleBadge,
    required this.title,
    required this.readTime,
    required this.tagline,
    required this.explainer,
    required this.quickCheck,
    required this.prompts,
  });
}

class ConceptCardCatalog {
  ConceptCardCatalog._();

  static const String stage1Foundation = 'stage_1_foundation';
  static const String stage2Assets = 'stage_2_assets';
  static const String stage3Charter = 'stage_3_charter';
  static const String stage4Sustain = 'stage_4_sustain';

  static const List<ConceptCardDefinition> all = [
    ConceptCardDefinition(
      id: stage1Foundation,
      stageNumber: 1,
      stage: stage1Foundation,
      moduleBadge: 'Modules 1–2 • Stage 1',
      title: 'ABCD Mindset & Personal Narrative',
      readTime: '60 sec',
      tagline:
          'Start with local strengths instead of deficit charity and ground your personal "why".',
      explainer:
          'Asset-Based Community Development (ABCD) builds on gifts, trusted hubs, and relationships already alive in your school or neighborhood rather than framing a community solely by what is broken. In Modules 1–2, you pair that strength-first lens with your own story and values.',
      quickCheck: QuickCheckScenario(
        question:
            'Quick Check: Which opening frame best reflects an Asset-Based (ABCD) mindset?',
        options: [
          QuickCheckOption(
            id: 'deficit',
            label: '“Our neighborhood has no tech skills, so my club will fix people’s laptops for them.”',
            feedback:
                'Careful—that treats neighbors as passive recipients and skips strengths already present (like the library, multilingual peers, and teachers). Try the asset-based frame.',
            isCorrect: false,
          ),
          QuickCheckOption(
            id: 'asset',
            label: '“Our library already runs a busy study hour; pairing CS Club peers with librarians can turn it into collaborative Chromebook coaching.”',
            feedback:
                'Spot on! You started by naming existing hubs, allies, and peer skills you can multiply together.',
            isCorrect: true,
          ),
        ],
      ),
      prompts: [
        ConceptPrompt(
          key: 'motivation',
          label: '1. Personal motivation & values (Personal Narrative)',
          hint: 'Why does this community issue matter to you personally?',
        ),
        ConceptPrompt(
          key: 'abcd_shift',
          label: '2. How ABCD changes how you view your neighborhood or school',
          hint: 'What existing talent, club, or space did you notice first?',
        ),
        ConceptPrompt(
          key: 'growth_goal',
          label: '3. Personal growth goal for this project',
          hint: 'e.g., Practice listening before pitching solutions or leading a peer team',
        ),
      ],
    ),
    ConceptCardDefinition(
      id: stage2Assets,
      stageNumber: 2,
      stage: stage2Assets,
      moduleBadge: 'Modules 4, 5 & 7 • Stage 2',
      title: '5-Bucket Community Asset Map',
      readTime: '90 sec',
      tagline:
          'Inventory at least 5 concrete resources across Individuals, Associations, Institutions, Physical Spaces & Local Economy.',
      explainer:
          'Before writing a project plan, map at least 5 real assets across the 5 ABCD buckets: (1) Individuals (students, elders, teachers), (2) Associations (clubs, PTAs, neighborhood groups), (3) Institutions (libraries, schools, nonprofits), (4) Physical Spaces (gyms, parks, study rooms), and (5) Local Economy / Connectors (shops, printers, transit).',
      quickCheck: QuickCheckScenario(
        question:
            'Quick Check: In the 5-bucket ABCD framework, which bucket fits a student robotics club or neighborhood block association?',
        options: [
          QuickCheckOption(
            id: 'associations',
            label: 'Associations (voluntary peer or civic groups)',
            feedback:
                'Correct! Clubs, PTAs, faith groups, and neighborhood associations are voluntary Associations—high-trust connectors for community engagement.',
            isCorrect: true,
          ),
          QuickCheckOption(
            id: 'spaces',
            label: 'Physical Spaces',
            feedback:
                'Physical Spaces are tangible places (rooms, gardens, gyms). A student club or block group is an Association.',
            isCorrect: false,
          ),
        ],
      ),
      prompts: [
        ConceptPrompt(
          key: 'mobilize_plan',
          label: '1. How you will connect or mobilize your 5 mapped assets',
          hint: 'e.g., Host workshops inside the library room while CS Club peers tutor',
        ),
        ConceptPrompt(
          key: 'connector_outreach',
          label: '2. Community engagement plan (who you are contacting first)',
          hint: 'Name the adult connector or student group leader and how you’ll reach out',
        ),
        ConceptPrompt(
          key: 'shared_benefit',
          label: '3. What local partners gain alongside students',
          hint: 'e.g., Library expands evening teen attendance; club members log mentorship',
        ),
      ],
    ),
    ConceptCardDefinition(
      id: stage3Charter,
      stageNumber: 3,
      stage: stage3Charter,
      moduleBadge: 'Modules 3, 6, 8–9 • Stage 3',
      title: 'Partnerships & Project Plan',
      readTime: '90 sec',
      tagline:
          'Co-design equal partnerships with adult stewards, set team norms, and turn goals into realistic milestones.',
      explainer:
          'Strong high school projects build equal partnerships rather than dropping unrequested plans onto busy community staff. Modules 3, 6, 8, and 9 focus on co-design, naming a Community Steward early, setting clear solo or team norms, and breaking big ideas into measurable milestones.',
      quickCheck: QuickCheckScenario(
        question:
            'Quick Check: Your partner librarian says afternoon teens prefer 1-on-1 drop-ins over a 45-minute lecture you already drafted. Best next step?',
        options: [
          QuickCheckOption(
            id: 'insist',
            label: 'Run your 45-minute lecture anyway so your original plan doesn’t change.',
            feedback:
                'Imposing a format partners didn’t ask for lowers turnout and strains trust. Co-design means adapting around real feedback.',
            isCorrect: false,
          ),
          QuickCheckOption(
            id: 'codesign',
            label: 'Co-design a 15-minute drop-in table format with the librarian and log the pivot.',
            feedback:
                'Exactly right! Co-designing with your Community Steward respects site context and becomes strong evidence of adaptability.',
            isCorrect: true,
          ),
        ],
      ),
      prompts: [
        ConceptPrompt(
          key: 'problem_statement',
          label: '1. Core problem statement grounded in mapped assets',
          hint: '1–2 sentences linking the specific need to the strengths at hand',
        ),
        ConceptPrompt(
          key: 'team_norms',
          label: '2. Team charter & communication norms (solo or peer group)',
          hint: 'Roles, weekly check-in cadence, and how you handle roadblocks',
        ),
        ConceptPrompt(
          key: 'partner_plan',
          label: '3. Partner & steward collaboration rhythm',
          hint: 'How often you update your Community Steward and Guidance Advisor',
        ),
      ],
    ),
    ConceptCardDefinition(
      id: stage4Sustain,
      stageNumber: 4,
      stage: stage4Sustain,
      moduleBadge: 'Modules 10–11 • Stage 4',
      title: 'Continuity Plan & Outcome Synthesis',
      readTime: '90 sec',
      tagline:
          'Hand off durable resources to your Community Steward and synthesize verified outcomes for advisors and applications.',
      explainer:
          'Service-learning shouldn’t vanish on graduation day. Modules 10–11 guide you to document reusable guides or roles for your named Community Steward (Sustainability Handoff Charter) and distill hours, partner quotes, and milestones into crisp presentation & portfolio evidence.',
      quickCheck: QuickCheckScenario(
        question:
            'Quick Check: What most makes a high school service project sustainable after you graduate?',
        options: [
          QuickCheckOption(
            id: 'steward_handoff',
            label: 'Transferring documented playbooks and training a successor alongside your Community Steward.',
            feedback:
                'Yes! Naming a Community Steward, documenting processes, and onboarding younger peers keeps community value alive.',
            isCorrect: true,
          ),
          QuickCheckOption(
            id: 'solo_hero',
            label: 'Keeping all notes on your personal phone until finals week.',
            feedback:
                'If everything lives in one student’s personal notes, the project disappears when you graduate.',
            isCorrect: false,
          ),
        ],
      ),
      prompts: [
        ConceptPrompt(
          key: 'post_grad_active',
          label: '1. What remains active with your Community Steward after your term ends',
          hint: 'e.g., Bilingual tip cards + 2 trained club sophomores at Eastside Library',
        ),
        ConceptPrompt(
          key: 'pivot_lesson',
          label: '2. Key lesson or pivot from community feedback',
          hint: 'What changed between your first plan and what worked in practice?',
        ),
        ConceptPrompt(
          key: 'presentation_takeaway',
          label: '3. Core takeaway for your final presentation & portfolio',
          hint: 'Action Verb + Verified Metric + Community Continuity outcome',
        ),
      ],
    ),
  ];

  static ConceptCardDefinition? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static List<ConceptCardDefinition> byStage(String stage) =>
      all.where((c) => c.stage == stage).toList();
}
