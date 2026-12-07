import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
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

  bool get isLiveAiAvailable =>
      DefaultFirebaseOptions.isConfigured && Firebase.apps.isNotEmpty;

  GenerativeModel? _buildModel() {
    if (!isLiveAiAvailable) return null;
    return FirebaseAI.googleAI().generativeModel(
      model: modelName,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 900,
      ),
      systemInstruction: Content.system(
        'You are the Teen Service Project (TSP) AI Reflection & Planning Copilot '
        'supporting youth participants (ages 16-24) and their supervisors. '
        'Be warm, crisp, encouraging, and practical—never robotic or patronizing. '
        'Label reflection/snapshot outputs as EDITABLE DRAFTS. Never fabricate '
        'hours, attendance, output metrics, or credentials not present in the context. '
        'End reflection drafts with 1-2 thoughtful coaching questions so the user keeps '
        'their authentic voice.',
      ),
    );
  }

  Future<String> generateResponse({
    required String userPrompt,
    required UserRole activeRole,
    required UserProfile currentUser,
    Placement? activePlacement,
    TimeLogPeriod? activeTimeLog,
    MonthlyReflection? activeReflection,
    LearningModule? activeModule,
    bool forceDemoFallback = false,
  }) async {
    final contextBlock = _buildContextSummary(
      activeRole: activeRole,
      currentUser: currentUser,
      activePlacement: activePlacement,
      activeTimeLog: activeTimeLog,
      activeReflection: activeReflection,
      activeModule: activeModule,
    );

    if (!forceDemoFallback && isLiveAiAvailable) {
      try {
        final model = _buildModel();
        if (model != null) {
          final response = await model.generateContent([
            Content.text(
              'Context:\n$contextBlock\n\nUser request:\n$userPrompt',
            ),
          ]);
          final text = response.text?.trim();
          if (text != null && text.isNotEmpty) {
            return text;
          }
        }
      } catch (_) {
        // Fall through cleanly to local Demo Mode helper if AI Logic call fails.
      }
    }

    return _demoModeReply(
      prompt: userPrompt,
      activeRole: activeRole,
      currentUser: currentUser,
      activePlacement: activePlacement,
      activeTimeLog: activeTimeLog,
      activeReflection: activeReflection,
      activeModule: activeModule,
    );
  }

  String _buildContextSummary({
    required UserRole activeRole,
    required UserProfile currentUser,
    Placement? activePlacement,
    TimeLogPeriod? activeTimeLog,
    MonthlyReflection? activeReflection,
    LearningModule? activeModule,
  }) {
    final buf = StringBuffer()
      ..writeln('Role: ${activeRole.displayLabel}')
      ..writeln('User: ${currentUser.fullName}');
    if (activePlacement != null) {
      buf.writeln(
        'Placement: ${activePlacement.title} at ${activePlacement.partnerOrg}',
      );
      for (final obj in activePlacement.objectives) {
        buf.writeln(
          '- Objective "${obj.title}": ${obj.cumulativeValue}/${obj.targetValue} ${obj.metricLabel}',
        );
      }
    }
    if (activeTimeLog != null) {
      buf.writeln(
        'Active Time Log (${activeTimeLog.memberName}): '
        '${activeTimeLog.periodTotal.toStringAsFixed(1)} hrs this period, '
        '${activeTimeLog.cumulativeTotal.toStringAsFixed(1)} / '
        '${activeTimeLog.targetCommitmentHours.toStringAsFixed(0)} hrs cumulative '
        '(${(activeTimeLog.commitmentPercent * 100).toStringAsFixed(1)}%). '
        'Breakdown — Placement: ${activeTimeLog.placementTotal.toStringAsFixed(1)}h, '
        'Project/TSP: ${activeTimeLog.projectTotal.toStringAsFixed(1)}h, '
        'Fundraising: ${activeTimeLog.fundraisingTotal.toStringAsFixed(1)}h, '
        'Service Day: ${activeTimeLog.serviceDayTotal.toStringAsFixed(1)}h, '
        'Training: ${activeTimeLog.trainingTotal.toStringAsFixed(1)}h.',
      );
    }
    if (activeReflection != null) {
      buf.writeln(
        'Active Reflection: ${activeReflection.periodLabel} (${activeReflection.status})',
      );
      buf.writeln(
        'Volunteers mobilized: ${activeReflection.communityMembersMobilized}',
      );
      if (activeReflection.snapshotsOfSuccess.trim().isNotEmpty) {
        buf.writeln(
          'Existing Snapshot note: ${activeReflection.snapshotsOfSuccess}',
        );
      }
    }
    if (activeModule != null) {
      buf.writeln(
        'E-Learning focus: ${activeModule.title} (${(activeModule.progressPercent * 100).round()}% done)',
      );
    }
    return buf.toString();
  }

  String _demoModeReply({
    required String prompt,
    required UserRole activeRole,
    required UserProfile currentUser,
    Placement? activePlacement,
    TimeLogPeriod? activeTimeLog,
    MonthlyReflection? activeReflection,
    LearningModule? activeModule,
  }) {
    final lower = prompt.toLowerCase();

    if (lower.contains('supervisor') ||
        lower.contains('review brief') ||
        lower.contains('30-second') ||
        (activeRole == UserRole.supervisor && lower.contains('brief'))) {
      final log = activeTimeLog;
      final msr = activeReflection;
      final logLine = log != null
          ? '• Time Log: ${log.periodTotal.toStringAsFixed(1)} hrs logged this period '
              '(${log.cumulativeTotal.toStringAsFixed(1)} / ${log.targetCommitmentHours.toStringAsFixed(0)} hrs cumulative, '
              '${(log.commitmentPercent * 100).toStringAsFixed(1)}%). '
              'Flags: ${log.lateCount} late, ${log.absentCount} absent.'
          : '• Time Log: No active time sheet selected.';
      final msrLine = msr != null
          ? '• Monthly Reflection (${msr.periodLabel}): Status `${msr.status}`. '
              '${msr.communityMembersMobilized} community members mobilized; '
              '${msr.actionCommitments.where((c) => c.status == 'blocked').length} blocked commitment(s) needing support.'
          : '• Monthly Reflection: Ready for review.';
      return '**30-Second Supervisor Review Brief (Editable Draft)**\n\n'
          'Member: **${log?.memberName ?? msr?.memberName ?? currentUser.fullName}**\n'
          '$logLine\n'
          '$msrLine\n'
          '• Pathways Momentum: ${msr?.pathways.fafsaCompleted == true ? "FAFSA complete" : "FAFSA pending"}, '
          '${msr?.pathways.collegeAppsCount ?? 0} apps submitted, '
          'target: ${msr?.pathways.targetInstitutionOrEmployer.isNotEmpty == true ? msr!.pathways.targetInstitutionOrEmployer : "Exploring"}.\n\n'
          '**Suggested Approval Feedback:**\n'
          '"Strong momentum this period! Let’s check in for 10 minutes on any blocked school permits so your April workshop stays on track."';
    }

    if (lower.contains('snapshot') || lower.contains('success')) {
      final org = activePlacement?.partnerOrg ?? 'your partner organization';
      final seedHighlight = activeReflection?.snapshotsOfSuccess.trim() ?? '';
      final extra = seedHighlight.isNotEmpty
          ? 'Based on your note ("$seedHighlight"), here is a polished version:\n\n'
          : '';
      return '**Snapshot of Success — Editable Draft**\n\n'
          '${extra}This month at **$org**, our youth team turned planning into visible neighborhood action. '
          'During our community event, a newer high school participant stepped up to coordinate volunteer check-ins '
          'and confidently walked neighbors through our project display—showing how peer mentoring creates real leadership confidence.\n\n'
          '**Coaching Check-In:**\n'
          '1. What specific quote or moment from that day stuck with you most?\n'
          '2. Would you like to attach a photo from the event before submitting?';
    }

    if (lower.contains('time') ||
        lower.contains('hours') ||
        lower.contains('summarize')) {
      if (activeTimeLog == null) {
        return 'Open a Time Log period first and I can summarize your exact hours by category without guessing any totals.';
      }
      return '**Monthly Time Log Summary — Editable Draft**\n\n'
          'Period: **${activeTimeLog.slotType}** (${activeTimeLog.status.toUpperCase()})\n'
          '• Total This Period: **${activeTimeLog.periodTotal.toStringAsFixed(1)} hrs**\n'
          '  - Placement / Core Work: ${activeTimeLog.placementTotal.toStringAsFixed(1)} hrs\n'
          '  - Project / TSP: ${activeTimeLog.projectTotal.toStringAsFixed(1)} hrs\n'
          '  - Fundraising: ${activeTimeLog.fundraisingTotal.toStringAsFixed(1)} hrs\n'
          '  - Service Day: ${activeTimeLog.serviceDayTotal.toStringAsFixed(1)} hrs\n'
          '  - Training & E-Learning: ${activeTimeLog.trainingTotal.toStringAsFixed(1)} hrs\n'
          '• Cumulative Progress: **${activeTimeLog.cumulativeTotal.toStringAsFixed(1)} / '
          '${activeTimeLog.targetCommitmentHours.toStringAsFixed(0)} hrs** '
          '(${(activeTimeLog.commitmentPercent * 100).toStringAsFixed(1)}% of commitment)\n\n'
          '**Quick Tip:** Remember to sync any newly completed E-Learning modules into your Training & E-Learning row before submitting!';
    }

    if (lower.contains('week') ||
        lower.contains('action') ||
        lower.contains('objective') ||
        lower.contains('break')) {
      final obj = activePlacement?.objectives.firstOrNull;
      final title = obj?.title ?? 'your primary Service Objective';
      final remaining = obj != null ? (obj.targetValue - obj.cumulativeValue) : 3;
      return '**Weekly Action Sprint — Editable Draft**\n'
          'Target Objective: **$title** (${remaining > 0 ? "$remaining remaining to target" : "target met!"})\n\n'
          '• **Week 1 (Outreach & Prep):** Message 4 prospective youth participants or school club leads; confirm room & snack budget.\n'
          '• **Week 2 (Co-Design):** Run a 20-minute prep huddle with peer co-facilitators and finalize your sign-in QR sheet.\n'
          '• **Week 3 (Delivery):** Host the session, capture 2 participant quotes, and log outputs directly in your MSR.\n'
          '• **Week 4 (Follow-Up):** Send recap notes to partners and update your supervisor on any blocked permits.\n\n'
          'Which week feels tightest right now so we can simplify it?';
    }

    if (lower.contains('lesson') ||
        lower.contains('study') ||
        lower.contains('learn') ||
        lower.contains('module')) {
      final mod = activeModule;
      final modTitle =
          mod?.title ?? 'Civic Leadership 101: Power, Voice & Public Systems';
      final org = activePlacement?.partnerOrg ?? 'your partner site';
      return '**E-Learning Study & Application Buddy**\n\n'
          'Module: **$modTitle**\n'
          '• **Core Takeaway:** Strong youth initiatives combine authentic lived experience with 1–2 concrete local metrics and an approachable facilitation structure (like Think–Pair–Share).\n'
          '• **How to Apply at $org:** Before your next workshop or mentor huddle, pick one 3-minute warm-up question pairs can discuss before sharing out.\n\n'
          'Want me to help turn your Applied Reflection answer into an Action Commitment?';
    }

    // Default: turn rough notes into an MSR reflection draft
    final org = activePlacement?.partnerOrg ?? 'Eastside Youth Civic Lab';
    final cleanNote = prompt.trim();
    return '**MSR Reflection Draft — Editable Draft**\n\n'
        'Based on your notes ("$cleanNote") and your placement at **$org**:\n\n'
        '• **Recent Activities & Progress:** This period I moved our service objectives forward by coordinating youth outreach, facilitating hands-on sessions, and keeping partner communication active.\n'
        '• **Planned Next Steps:** Confirm upcoming venue logistics, follow up with newly onboarded peer leaders, and document attendance outputs for our next milestone.\n'
        '• **Continuous Learning Needed:** Quick facilitation templates for engaging first-time youth attendees.\n\n'
        '**Coaching Questions (to keep your authentic voice):**\n'
        '1. What surprised you most about how participants responded this week?\n'
        '2. Is there one specific number (attendees, mentors, hours) you want to verify before saving?';
  }
}
