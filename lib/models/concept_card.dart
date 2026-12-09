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

class ConceptCardDefinition {
  final String id;
  final String title;
  final String stage; // 'ideate' | 'checkin' | 'translate'
  final String readTime;
  final String tagline;
  final String explainer;
  final List<ConceptPrompt> prompts;
  final String aiCoachPrompt;

  const ConceptCardDefinition({
    required this.id,
    required this.title,
    required this.stage,
    required this.readTime,
    required this.tagline,
    required this.explainer,
    required this.prompts,
    required this.aiCoachPrompt,
  });
}

class ConceptCardCatalog {
  ConceptCardCatalog._();

  static const List<ConceptCardDefinition> all = [
    ConceptCardDefinition(
      id: 'asset_mapping',
      title: 'Asset Mapping',
      stage: 'ideate',
      readTime: '60 sec',
      tagline: 'Map neighborhood strengths & allies before defining a problem.',
      explainer:
          'Community work stalls when you start with a blank map or only list deficits. Asset Mapping spots trusted gathering spaces, student clubs, local mentors, and neighborhood skills already in motion so your project multiplies existing strengths.',
      prompts: [
        ConceptPrompt(
          key: 'spaces',
          label: '1. Physical spaces & neighborhood hubs',
          hint: 'e.g., Public library teen room, school commons, community garden',
        ),
        ConceptPrompt(
          key: 'allies',
          label: '2. Local allies, clubs, or mentors',
          hint: 'e.g., Youth librarian, robotics club officers, PTA liaison',
        ),
        ConceptPrompt(
          key: 'leverage',
          label: '3. How your project builds on one existing asset',
          hint: 'e.g., Hosting tech clinics during existing Tuesday study hours',
        ),
      ],
      aiCoachPrompt:
          'Help me apply Asset Mapping to my active project and spot 3 local spaces or allies to collaborate with.',
    ),
    ConceptCardDefinition(
      id: 'design_thinking',
      title: 'Design Thinking',
      stage: 'ideate',
      readTime: '90 sec',
      tagline: 'Frame a human-centered need, prototype small, and iterate fast.',
      explainer:
          'Instead of spending months designing an event nobody asked for, Design Thinking moves through Empathize → Frame the Real Bottleneck → Test a Tiny Prototype → Iterate based on what peers actually do.',
      prompts: [
        ConceptPrompt(
          key: 'problem_frame',
          label: '1. Human-centered problem framing',
          hint: 'Who faces what specific barrier, and why does it matter?',
        ),
        ConceptPrompt(
          key: 'prototype',
          label: '2. Small prototype you can test this week',
          hint: 'e.g., 1-hour drop-in desk, 5-minute QR poll, pilot workshop',
        ),
        ConceptPrompt(
          key: 'iteration',
          label: '3. What you adjusted after real feedback',
          hint: 'e.g., Switched from long flyers to 15-second peer demos',
        ),
      ],
      aiCoachPrompt:
          'Walk me through a fast Design Thinking prototype & iteration test for my active service project.',
    ),
    ConceptCardDefinition(
      id: 'stakeholder_listening',
      title: 'Stakeholder Listening',
      stage: 'checkin',
      readTime: '60 sec',
      tagline: 'Listen respectfully to residents & peers affected by an issue.',
      explainer:
          'The people closest to a neighborhood challenge already hold essential context. Short, respectful listening conversations—asking open questions and reflecting back what you heard—keep your work grounded and build genuine trust.',
      prompts: [
        ConceptPrompt(
          key: 'who',
          label: '1. Who you listened with (peers, neighbors, staff)',
          hint: 'e.g., 6 freshman students & 2 neighborhood seniors',
        ),
        ConceptPrompt(
          key: 'insight',
          label: '2. Key quote or insight captured',
          hint: 'What surprised you or changed an assumption?',
        ),
        ConceptPrompt(
          key: 'response',
          label: '3. How you acted on what you heard',
          hint: 'e.g., Added bilingual step-by-step Chromebook tip cards',
        ),
      ],
      aiCoachPrompt:
          'Suggest 4 respectful, open-ended Stakeholder Listening questions I can ask peers or neighbors this week.',
    ),
    ConceptCardDefinition(
      id: 'impact_reflection',
      title: 'Impact Reflection',
      stage: 'translate',
      readTime: '90 sec',
      tagline: 'Connect daily tasks to outcomes, skills & personal growth.',
      explainer:
          'Resume reviewers and admissions readers skip generic chores ("helped at events"). Impact Reflection translates your day-to-day check-ins into Action Verb + Measurable Community Outcome + Transferable Skill & Personal Growth.',
      prompts: [
        ConceptPrompt(
          key: 'outcome',
          label: '1. Measurable community outcome',
          hint: 'e.g., Guided 18 neighbors through setup; cut waitlist time in half',
        ),
        ConceptPrompt(
          key: 'skills',
          label: '2. Transferable skills practiced',
          hint: 'e.g., Bilingual facilitation, triage debugging, team scheduling',
        ),
        ConceptPrompt(
          key: 'growth',
          label: '3. Personal growth or perspective shift',
          hint: 'What changed in how you collaborate or see your career path?',
        ),
      ],
      aiCoachPrompt:
          'Use Impact Reflection to turn my logged check-ins and project notes into sharp resume bullets and personal growth takeaways.',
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
