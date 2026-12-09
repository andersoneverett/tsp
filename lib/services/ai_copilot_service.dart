import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:intl/intl.dart';

import '../models/models.dart';

class CopilotMessage {
  final String id;
  final bool isUser;
  final String text;
  final bool isDraft;
  final DateTime timestamp;

  const CopilotMessage({
    required this.id,
    required this.isUser,
    required this.text,
    this.isDraft = false,
    required this.timestamp,
  });
}

class AiCopilotService {
  static const String modelName = 'gemini-4-hydrogen';

  String? lastFallbackNotice;

  bool get isLiveAiAvailable => Firebase.apps.isNotEmpty;

  GenerativeModel? _buildModel() {
    if (!isLiveAiAvailable) return null;
    return FirebaseAI.googleAI(auth: FirebaseAuth.instance).generativeModel(
      model: modelName,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 1000,
      ),
      systemInstruction: Content.system(
        'You are the Teen Service Project (TSP) Artifact Generator & Coaching Assistant '
        'for youth ages 16-24 doing High School Service-Learning, Bridge/Gap Years, '
        'Paid Service Years, or Independent Community Projects. '
        'Synthesize only verified facts from the user\'s project scope, Concept Card '
        'responses (Asset Mapping, Design Thinking, Stakeholder Listening, Impact Reflection), '
        'and Milestone Check-Ins. Never invent hours, metrics, or credentials. '
        'Label outputs as EDITABLE DRAFTS.',
      ),
    );
  }

  Future<String> generateResumeBullets({
    required UserProfile user,
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
    bool forceDemoFallback = false,
  }) async {
    final context = _buildContext(user: user, project: project, checkIns: checkIns);
    const prompt =
        'Generate 3-5 crisp, action-verb resume bullet points strictly grounded in '
        'the logged project scope, Concept Card notes, and Milestone Check-Ins above. '
        'Format each line starting with "• ".';

    final live = await _tryLiveAi(
      context: context,
      prompt: prompt,
      forceDemoFallback: forceDemoFallback,
    );
    if (live != null) return live;

    return _demoResumeBullets(user: user, project: project, checkIns: checkIns);
  }

  Future<({String commonAppSummary, String essayDraft})> generateCollegeEssayDraft({
    required UserProfile user,
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
    bool forceDemoFallback = false,
  }) async {
    final fallbackSummary = _demoCommonAppSummary(project: project, checkIns: checkIns);
    final context = _buildContext(user: user, project: project, checkIns: checkIns);
    const prompt =
        'Write: (1) On the first line prefixed with "COMMON_APP_150: ", a <=150 character '
        'Common App Activity description strictly grounded in real counts; and '
        '(2) A 2-paragraph Common App / scholarship narrative draft weaving together '
        'the user\'s Stakeholder Listening insight and Impact Reflection.';

    final live = await _tryLiveAi(
      context: context,
      prompt: prompt,
      forceDemoFallback: forceDemoFallback,
    );
    if (live != null) {
      final lines = live.split('\n');
      String summary = fallbackSummary;
      final bodyLines = <String>[];
      for (final line in lines) {
        if (line.trim().startsWith('COMMON_APP_150:')) {
          final parsed = line.trim().replaceFirst('COMMON_APP_150:', '').trim();
          if (parsed.isNotEmpty) {
            summary = parsed.length > 150 ? parsed.substring(0, 150) : parsed;
          }
        } else {
          bodyLines.add(line);
        }
      }
      final body = bodyLines.join('\n').trim();
      return (
        commonAppSummary: summary,
        essayDraft: body.isNotEmpty ? body : live,
      );
    }

    return (
      commonAppSummary: fallbackSummary,
      essayDraft: _demoCollegeEssay(user: user, project: project, checkIns: checkIns),
    );
  }

  Future<String> generateVerifiedPortfolioSummary({
    required UserProfile user,
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
  }) async {
    return _demoPortfolioSummary(user: user, project: project, checkIns: checkIns);
  }

  Future<String> generateCoachingReply({
    required String userPrompt,
    required UserProfile user,
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
    bool forceDemoFallback = false,
  }) async {
    final context = _buildContext(user: user, project: project, checkIns: checkIns);
    final live = await _tryLiveAi(
      context: context,
      prompt: userPrompt,
      forceDemoFallback: forceDemoFallback,
    );
    if (live != null) return live;

    final lower = userPrompt.toLowerCase();
    if (lower.contains('resume') || lower.contains('bullet')) {
      return '**Resume Bullets — Editable AI Draft**\n\n'
          '${_demoResumeBullets(user: user, project: project, checkIns: checkIns)}';
    }
    if (lower.contains('essay') ||
        lower.contains('college') ||
        lower.contains('common app')) {
      final res = (
        commonAppSummary: _demoCommonAppSummary(project: project, checkIns: checkIns),
        essayDraft: _demoCollegeEssay(user: user, project: project, checkIns: checkIns),
      );
      return '**Common App (150 chars) & Essay — Editable AI Draft**\n\n'
          '**Common App Activity (${res.commonAppSummary.length}/150 chars):**\n'
          '${res.commonAppSummary}\n\n'
          '**Narrative Draft:**\n${res.essayDraft}';
    }
    if (lower.contains('portfolio') || lower.contains('summary')) {
      return '**Verified Civic Portfolio — Editable Draft**\n\n'
          '${_demoPortfolioSummary(user: user, project: project, checkIns: checkIns)}';
    }
    if (lower.contains('asset mapping')) {
      final partner = project?.partnerOrg ?? 'your community site';
      return '**Asset Mapping Coach — Editable Draft**\n\n'
          'For **$partner**, try mapping:\n'
          '• **Spaces:** Branch libraries, school study halls, or rec center lobbies.\n'
          '• **Allies:** Student club officers, librarians, PTA leads, or local mentors.\n'
          '• **Next Step:** Save these 3 prompts right on your project\'s Asset Mapping card so they carry into your Portfolio.';
    }
    if (lower.contains('design thinking')) {
      return '**Design Thinking Micro-Sprint — Editable Draft**\n\n'
          '1. **Frame:** Name the exact hurdle peers face in 1 sentence.\n'
          '2. **Prototype:** Test a 1-hour low-cost pilot (e.g., 1-page visual guide or 5-minute listening table).\n'
          '3. **Iterate:** Record what changed in your Design Thinking card after the first test.';
    }
    if (lower.contains('stakeholder') || lower.contains('listening')) {
      return '**Stakeholder Listening Prompts — Editable Draft**\n\n'
          '• *"What is already working in this neighborhood or school that we should build on?"*\n'
          '• *"What feels hardest or most confusing right now?"*\n'
          '• *"If we tested one quick change next week, what would make it worth showing up?"*\n\n'
          'Log the quote you hear inside your next **Milestone Check-In**!';
    }

    final totalHours =
        checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    return '**Impact Reflection Coach — Editable Draft**\n\n'
        'Based on **${project?.title ?? 'your service project'}** '
        '(${totalHours.toStringAsFixed(1)}h across ${checkIns.length} check-ins):\n\n'
        '• **What Stands Out:** You are connecting daily hours to real peer insights.\n'
        '• **Try Next:** Open **Artifacts** to refresh your Resume Bullets and Common App narrative directly from your saved Concept Card notes.';
  }

  Future<String?> _tryLiveAi({
    required String context,
    required String prompt,
    required bool forceDemoFallback,
  }) async {
    lastFallbackNotice = null;
    if (forceDemoFallback || !isLiveAiAvailable) return null;
    try {
      final model = _buildModel();
      if (model == null) return null;
      final response = await model.generateContent([
        Content.text('Context:\n$context\n\nRequest:\n$prompt'),
      ]);
      final text = response.text?.trim();
      if (text != null && text.isNotEmpty) return text;
      lastFallbackNotice =
          'Live AI Coach returned an empty response, so this draft was built directly from your logged project and check-ins.';
    } catch (e) {
      debugPrint('TSP AI Coach fallback triggered: $e');
      lastFallbackNotice =
          'Live AI Coach could not be reached right now, so this draft was built directly from your logged project and check-ins.';
    }
    return null;
  }

  String _buildContext({
    required UserProfile user,
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
  }) {
    final buf = StringBuffer()
      ..writeln('User: ${user.fullName} (Age ${user.age ?? '16-24'})')
      ..writeln('Track: ${user.serviceTrack} • Target Year: ${user.targetTransitionYear}')
      ..writeln('Career/College Goals: ${user.careerCollegeGoals}');

    if (project != null) {
      buf
        ..writeln('Project: ${project.title} at ${project.partnerOrg}')
        ..writeln('Community Need: ${project.communityNeed}')
        ..writeln('Target Hours: ${project.targetHours.toStringAsFixed(0)}');
      for (final m in project.milestones) {
        buf.writeln(
          '- Milestone "${m.title}": ${m.currentCount}/${m.targetCount} ${m.metricLabel}',
        );
      }
      for (final card in ConceptCardCatalog.all) {
        final answers = project.responsesForConcept(card.id);
        if (answers.isNotEmpty) {
          buf.writeln('Concept Card [${card.title}]:');
          answers.forEach((k, v) {
            if (v.trim().isNotEmpty) buf.writeln('  $k: $v');
          });
        }
      }
    }

    final totalHours = checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    buf.writeln(
      'Check-Ins (${checkIns.length} logged, ${totalHours.toStringAsFixed(1)}h total):',
    );
    for (final c in checkIns.take(5)) {
      buf.writeln(
        '- ${DateFormat.yMMMd().format(c.date)} | ${c.title} (${c.hoursLogged}h, ${c.category}) '
        '| Listening: ${c.stakeholderInsight} | Reflection: ${c.impactReflection}',
      );
    }
    return buf.toString();
  }

  String _demoResumeBullets({
    required UserProfile user,
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
  }) {
    final totalHours = checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    final org = project?.partnerOrg ?? 'Community Partner';
    final lines = <String>[];
    if (project != null) {
      for (final m in project.milestones) {
        lines.add(
          '• ${m.title} at $org, achieving ${m.currentCount} of ${m.targetCount} ${m.metricLabel.toLowerCase()}.',
        );
      }
      final designNote = project.responsesForConcept('design_thinking')['prototype'] ?? '';
      if (designNote.trim().isNotEmpty) {
        lines.add(
          '• Applied Design Thinking to prototype and iterate solutions: ${designNote.trim()}',
        );
      }
      final impactSkills = project.responsesForConcept('impact_reflection')['skills'] ?? '';
      if (impactSkills.trim().isNotEmpty) {
        lines.add('• Built core capabilities in ${impactSkills.trim()}.');
      }
    }
    lines.add(
      '• Documented ${totalHours.toStringAsFixed(1)} ${user.serviceTrack} hours across ${checkIns.length} timestamped milestone check-ins.',
    );
    return lines.join('\n');
  }

  String _demoCommonAppSummary({
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
  }) {
    final totalHours = checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    final org = project?.partnerOrg ?? 'local partner';
    final firstMilestone = project != null && project.milestones.isNotEmpty
        ? '${project.milestones.first.currentCount} ${project.milestones.first.metricLabel.toLowerCase()}'
        : '${checkIns.length} check-ins';
    final raw =
        '${project?.title ?? 'Community Service'} ($org): logged ${totalHours.toStringAsFixed(1)}h across ${checkIns.length} check-ins; delivered $firstMilestone via peer listening & iteration.';
    return raw.length > 150 ? '${raw.substring(0, 147)}...' : raw;
  }

  String _demoCollegeEssay({
    required UserProfile user,
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
  }) {
    final org = project?.partnerOrg ?? 'my community partner';
    final insight = checkIns
        .map((c) => c.stakeholderInsight.trim())
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');
    final reflection = checkIns
        .map((c) => c.impactReflection.trim())
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');
    final goal = user.careerCollegeGoals.trim().isNotEmpty
        ? user.careerCollegeGoals.trim()
        : 'my future college and career work';

    final scene = insight.isNotEmpty
        ? insight
        : 'Listening to peers and neighbors reshaped how we designed every session.';
    final growth = reflection.isNotEmpty
        ? reflection
        : 'I learned that steady listening and small tests matter more than flashy one-off plans.';

    return 'While working on ${project?.title ?? 'my community project'} at $org during my ${user.serviceTrack}, one moment stayed with me: $scene\n\n'
        'That realization shifted how I approached the work. $growth '
        'By grounding daily hours in Asset Mapping, Design Thinking, and Stakeholder Listening, I turned everyday check-ins into measurable community progress—a mindset I will carry forward into $goal.';
  }

  String _demoPortfolioSummary({
    required UserProfile user,
    required ServiceProject? project,
    required List<MilestoneCheckIn> checkIns,
  }) {
    final totalHours = checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    final buf = StringBuffer()
      ..writeln('VERIFIED CIVIC & SERVICE PORTFOLIO')
      ..writeln('Participant: ${user.fullName} (Age ${user.age ?? '16–24'})')
      ..writeln('Track: ${user.serviceTrack} • Target Year: ${user.targetTransitionYear}')
      ..writeln('Goal: ${user.careerCollegeGoals}')
      ..writeln('');

    if (project != null) {
      buf
        ..writeln('Project: ${project.title}')
        ..writeln('Partner / Site: ${project.partnerOrg}')
        ..writeln('Community Need: ${project.communityNeed}')
        ..writeln(
          'Hours Logged: ${totalHours.toStringAsFixed(1)} / ${project.targetHours.toStringAsFixed(0)} hrs goal',
        )
        ..writeln('')
        ..writeln('Milestones:');
      for (final m in project.milestones) {
        buf.writeln('  • ${m.title}: ${m.currentCount} / ${m.targetCount} ${m.metricLabel}');
      }
      final applied = ConceptCardCatalog.all
          .where((c) => project.isConceptSaved(c.id))
          .map((c) => c.title)
          .toList();
      buf
        ..writeln('')
        ..writeln('Applied Concept Cards: ${applied.isEmpty ? 'In progress' : applied.join(', ')}')
        ..writeln('')
        ..writeln('Timestamped Milestone Check-Ins:');
      for (final c in checkIns) {
        buf.writeln(
          '  • ${DateFormat.yMMMd().format(c.date)} — ${c.title} (${c.hoursLogged.toStringAsFixed(1)}h, ${c.category})',
        );
      }
    }
    return buf.toString().trimRight();
  }
}
