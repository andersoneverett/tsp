import 'package:intl/intl.dart';

import '../models/models.dart';

/// Purely deterministic (zero network or AI calls) builder that converts
/// logged project scope, Concept Card notes, milestones, and Milestone Check-Ins
/// into editable career, Common App, and counselor-ready drafts.
class ArtifactBuilderService {
  const ArtifactBuilderService();

  String buildResumeBullets(
    UserProfile user,
    ServiceProject? project,
    List<MilestoneCheckIn> checkIns,
  ) {
    final totalHours =
        checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    final org = project?.partnerOrg ?? 'Community Partner';
    final lines = <String>[];

    if (project != null) {
      for (final m in project.milestones) {
        lines.add(
          '• ${m.title} at $org, achieving ${m.currentCount} of ${m.targetCount} ${m.metricLabel.toLowerCase()}.',
        );
      }

      final designNote =
          project.responsesForConcept('design_thinking')['prototype'] ?? '';
      if (designNote.trim().isNotEmpty) {
        lines.add(
          '• Applied Design Thinking to prototype and iterate solutions: ${designNote.trim()}',
        );
      }

      final impactSkills =
          project.responsesForConcept('impact_reflection')['skills'] ?? '';
      if (impactSkills.trim().isNotEmpty) {
        lines.add(
          '• Strengthened transferable skills in ${impactSkills.trim()}.',
        );
      }
    }

    final listeningInsight = checkIns
        .map((c) => c.stakeholderInsight.trim())
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');
    if (listeningInsight.isNotEmpty && lines.length < 4) {
      lines.add(
        '• Adapted project delivery using Stakeholder Listening feedback: $listeningInsight',
      );
    }

    lines.add(
      '• Documented ${totalHours.toStringAsFixed(1)} ${user.serviceTrack} hours across ${checkIns.length} timestamped milestone check-ins.',
    );

    return lines.take(5).join('\n');
  }

  ({String commonApp150, String essayScaffold}) buildCommonAppAndEssayScaffold(
    UserProfile user,
    ServiceProject? project,
    List<MilestoneCheckIn> checkIns,
  ) {
    final totalHours =
        checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    final org = project?.partnerOrg ?? 'local partner';
    final firstMilestone = project != null && project.milestones.isNotEmpty
        ? '${project.milestones.first.currentCount} ${project.milestones.first.metricLabel.toLowerCase()}'
        : '${checkIns.length} check-ins';
    final rawSummary =
        '${project?.title ?? 'Service Project'} ($org): logged ${totalHours.toStringAsFixed(1)}h across ${checkIns.length} check-ins; achieved $firstMilestone via peer listening.';
    final commonApp150 = rawSummary.length > 150
        ? '${rawSummary.substring(0, 147)}...'
        : rawSummary;

    final assetSpaces =
        project?.responsesForConcept('asset_mapping')['spaces'] ?? '';
    final assetAllies =
        project?.responsesForConcept('asset_mapping')['allies'] ?? '';
    final listeningInsight = checkIns
        .map((c) => c.stakeholderInsight.trim())
        .firstWhere(
          (s) => s.isNotEmpty,
          orElse: () =>
              project?.responsesForConcept('stakeholder_listening')['insight'] ??
              '',
        );
    final listeningResponse =
        project?.responsesForConcept('stakeholder_listening')['response'] ?? '';
    final prototypeNote =
        project?.responsesForConcept('design_thinking')['prototype'] ?? '';
    final iterationNote =
        project?.responsesForConcept('design_thinking')['iteration'] ?? '';
    final impactOutcome =
        project?.responsesForConcept('impact_reflection')['outcome'] ?? '';
    final impactGrowth =
        project?.responsesForConcept('impact_reflection')['growth'] ?? '';
    final latestReflection = checkIns
        .map((c) => c.impactReflection.trim())
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');

    final buf = StringBuffer()
      ..writeln(
        'EDITABLE 4-PART REFLECTION OUTLINE — ${project?.title ?? 'High School Service Project'} ($org)',
      )
      ..writeln('')
      ..writeln('1. Community Assets Mapped')
      ..writeln(
        assetSpaces.trim().isNotEmpty || assetAllies.trim().isNotEmpty
            ? '• Existing strengths & partners: ${[assetSpaces.trim(), assetAllies.trim()].where((s) => s.isNotEmpty).join(' • ')}'
            : '• Note the school or neighborhood spaces, teachers, clubs, or local stewards you built upon.',
      )
      ..writeln('')
      ..writeln('2. Stakeholder Listening')
      ..writeln(
        listeningInsight.trim().isNotEmpty
            ? '• Quote or barrier heard: "$listeningInsight"'
            : '• Add one specific quote or observation from a student, neighbor, or community partner.',
      )
      ..writeln(
        listeningResponse.trim().isNotEmpty
            ? '• How you listened & adjusted: $listeningResponse'
            : '• Describe how listening changed what you built.',
      )
      ..writeln('')
      ..writeln('3. Action & Pivot')
      ..writeln(
        '• Logged effort: ${totalHours.toStringAsFixed(1)} hours across ${checkIns.length} check-ins ($firstMilestone).',
      );
    if (prototypeNote.trim().isNotEmpty || iterationNote.trim().isNotEmpty) {
      buf.writeln(
        '• What you tested & changed: ${[prototypeNote.trim(), iterationNote.trim()].where((s) => s.isNotEmpty).join(' → ')}',
      );
    }
    if (latestReflection.isNotEmpty) {
      buf.writeln('• Reflection log highlight: $latestReflection');
    }
    buf
      ..writeln('')
      ..writeln('4. Community Continuity & Next Step')
      ..writeln(
        impactOutcome.trim().isNotEmpty
            ? '• Outcome sustained with $org: $impactOutcome'
            : '• Explain who will steward or sustain this work at $org after your term ends.',
      )
      ..writeln(
        impactGrowth.trim().isNotEmpty
            ? '• Personal takeaway: $impactGrowth'
            : '• Connect what you learned to your goals (${user.careerCollegeGoals.trim().isNotEmpty ? user.careerCollegeGoals.trim() : 'Class of ${user.targetTransitionYear}'}).',
      );

    return (
      commonApp150: commonApp150,
      essayScaffold: buf.toString().trimRight(),
    );
  }

  String buildVerifiedPortfolioSummary(
    UserProfile user,
    ServiceProject? project,
    List<MilestoneCheckIn> checkIns,
  ) {
    final totalHours =
        checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    final buf = StringBuffer()
      ..writeln('VERIFIED HIGH SCHOOL SERVICE-LEARNING SUMMARY')
      ..writeln(
        'Student: ${user.fullName} (Class of ${user.targetTransitionYear}${user.age != null ? ' • Age ${user.age}' : ''})',
      )
      ..writeln('Context: ${user.serviceTrack}');
    if (user.careerCollegeGoals.trim().isNotEmpty) {
      buf.writeln('Post-Graduation Goal: ${user.careerCollegeGoals.trim()}');
    }
    buf.writeln('');

    if (project != null) {
      buf
        ..writeln('Project: ${project.title}')
        ..writeln('Community Partner / Site: ${project.partnerOrg}')
        ..writeln('Community Need: ${project.communityNeed}')
        ..writeln(
          'Service Term: ${DateFormat.yMMMd().format(project.startDate)} – ${DateFormat.yMMMd().format(project.endDate)}',
        )
        ..writeln(
          'Verified Hours Logged: ${totalHours.toStringAsFixed(1)} / ${project.targetHours.toStringAsFixed(0)} hrs goal',
        )
        ..writeln('')
        ..writeln('Milestones:');
      for (final m in project.milestones) {
        buf.writeln(
          '  • ${m.title}: ${m.currentCount} / ${m.targetCount} ${m.metricLabel}',
        );
      }

      final applied = ConceptCardCatalog.all
          .where((c) => project.isConceptSaved(c.id))
          .map((c) => c.title)
          .toList();
      buf
        ..writeln('')
        ..writeln(
          'Completed Concept Playbooks: ${applied.isEmpty ? 'In progress' : applied.join(', ')}',
        )
        ..writeln('')
        ..writeln('Timestamped Milestone Check-Ins (${checkIns.length}):');
      for (final c in checkIns) {
        buf.writeln(
          '  • ${DateFormat.yMMMd().format(c.date)} — ${c.title} (${c.hoursLogged.toStringAsFixed(1)}h, ${c.category})',
        );
      }
      buf
        ..writeln('')
        ..writeln('Advisor / Community Steward Sign-Off:')
        ..writeln(
          '  Partner Contact (${project.partnerOrg}) / School Advisor: ______________________   Date: __________',
        );
    }

    return buf.toString().trimRight();
  }
}
