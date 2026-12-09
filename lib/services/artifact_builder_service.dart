import 'package:intl/intl.dart';

import '../models/models.dart';

/// Purely deterministic (zero network or AI calls) builder that converts
/// logged project scope, 4-stage ABCD curriculum notes, 5-bucket assets,
/// steward/advisor records, and Milestone Check-Ins into editable drafts.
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

      if (project.mappedAssets.isNotEmpty) {
        final assetNames =
            project.mappedAssets.take(3).map((a) => a.name).join(', ');
        lines.add(
          '• Mapped ${project.mappedAssets.length} community assets ($assetNames) to mobilize local strengths with $org.',
        );
      }

      final charterNotes =
          project.responsesForConcept(ConceptCardCatalog.stage4Sustain);
      final pivot = charterNotes['pivot_lesson'] ?? '';
      if (pivot.trim().isNotEmpty && lines.length < 4) {
        lines.add('• Iterated project delivery from community feedback: ${pivot.trim()}');
      }

      if (project.stewardName.trim().isNotEmpty && lines.length < 4) {
        lines.add(
          '• Established continuity handoff with Community Steward ${project.stewardName.trim()}${project.stewardOrg.trim().isNotEmpty ? ' (${project.stewardOrg.trim()})' : ''}.',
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
    final assetClause = project != null && project.mappedAssets.isNotEmpty
        ? '; mapped ${project.mappedAssets.length} local assets'
        : '';
    final rawSummary =
        '${project?.title ?? 'Service Project'} ($org): logged ${totalHours.toStringAsFixed(1)}h across ${checkIns.length} check-ins; $firstMilestone$assetClause.';
    final commonApp150 = rawSummary.length > 150
        ? '${rawSummary.substring(0, 147)}...'
        : rawSummary;

    final stage1 =
        project?.responsesForConcept(ConceptCardCatalog.stage1Foundation) ??
            const {};
    final stage2 =
        project?.responsesForConcept(ConceptCardCatalog.stage2Assets) ??
            const {};
    final stage3 =
        project?.responsesForConcept(ConceptCardCatalog.stage3Charter) ??
            const {};
    final stage4 =
        project?.responsesForConcept(ConceptCardCatalog.stage4Sustain) ??
            const {};

    final listeningEntry = checkIns.firstWhere(
      (c) => c.stakeholderInsight.trim().isNotEmpty,
      orElse: () => MilestoneCheckIn(
        id: '',
        userId: user.id,
        projectId: project?.id ?? '',
        date: DateTime.now(),
        title: '',
        hoursLogged: 0,
        createdAt: DateTime.now(),
      ),
    );
    final latestReflection = checkIns
        .map((c) => c.impactReflection.trim())
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');
    final evidenceHighlight = checkIns
        .map((c) => c.evidenceNote.trim())
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');

    final buf = StringBuffer()
      ..writeln(
        'EDITABLE 4-PART REFLECTION OUTLINE — ${project?.title ?? 'High School Service Project'} ($org)',
      )
      ..writeln('')
      ..writeln('1. Community Assets Mapped');
    if (project != null && project.mappedAssets.isNotEmpty) {
      final listText = project.mappedAssets
          .take(5)
          .map((a) => '${a.name} (${a.bucket})')
          .join('; ');
      buf.writeln('• ${project.mappedAssets.length} mapped ABCD assets: $listText.');
    } else if ((stage2['mobilize_plan'] ?? '').trim().isNotEmpty) {
      buf.writeln('• ${stage2['mobilize_plan']!.trim()}');
    } else {
      buf.writeln(
        '• Note the school or neighborhood spaces, associations, and stewards you mapped.',
      );
    }
    if ((stage1['abcd_shift'] ?? '').trim().isNotEmpty) {
      buf.writeln('• ABCD perspective: ${stage1['abcd_shift']!.trim()}');
    }

    buf
      ..writeln('')
      ..writeln('2. Stakeholder Listening');
    if (listeningEntry.stakeholderInsight.trim().isNotEmpty) {
      final partnerPrefix = listeningEntry.listeningPartner.trim().isNotEmpty
          ? '${listeningEntry.listeningPartner.trim()}: '
          : '';
      buf.writeln(
        '• $partnerPrefix"${listeningEntry.stakeholderInsight.trim()}"',
      );
    } else {
      buf.writeln(
        '• Add one specific quote or insight from a student, neighbor, or Community Steward.',
      );
    }
    if ((stage3['partner_plan'] ?? '').trim().isNotEmpty) {
      buf.writeln('• Co-design rhythm: ${stage3['partner_plan']!.trim()}');
    }

    buf
      ..writeln('')
      ..writeln('3. Action & Pivot')
      ..writeln(
        '• Logged effort: ${totalHours.toStringAsFixed(1)} hours across ${checkIns.length} check-ins ($firstMilestone).',
      );
    if (evidenceHighlight.isNotEmpty) {
      buf.writeln('• Tangible output: $evidenceHighlight');
    }
    if ((stage4['pivot_lesson'] ?? '').trim().isNotEmpty) {
      buf.writeln('• Pivot / lesson learned: ${stage4['pivot_lesson']!.trim()}');
    } else if (latestReflection.isNotEmpty) {
      buf.writeln('• Reflection highlight: $latestReflection');
    }

    buf
      ..writeln('')
      ..writeln('4. Community Continuity & Next Step');
    if ((stage4['post_grad_active'] ?? '').trim().isNotEmpty) {
      buf.writeln('• Sustained outcome: ${stage4['post_grad_active']!.trim()}');
    } else if (project != null && project.handoffPlan.trim().isNotEmpty) {
      buf.writeln('• Handoff charter: ${project.handoffPlan.trim()}');
    } else {
      buf.writeln(
        '• Describe who will steward this work at $org after your term ends.',
      );
    }
    if ((stage4['presentation_takeaway'] ?? '').trim().isNotEmpty) {
      buf.writeln(
        '• Presentation takeaway: ${stage4['presentation_takeaway']!.trim()}',
      );
    } else {
      buf.writeln(
        '• Personal goal connection: ${user.careerCollegeGoals.trim().isNotEmpty ? user.careerCollegeGoals.trim() : 'Class of ${user.targetTransitionYear}'}',
      );
    }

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
        ..writeln(
          'ABCD Progression: Stage ${project.currentStage}/4 • ${project.mappedAssets.length} / 5 Community Assets Mapped',
        )
        ..writeln('');

      if (project.mappedAssets.isNotEmpty) {
        buf.writeln('5-Bucket Community Asset Map:');
        for (final asset in project.mappedAssets) {
          buf.writeln(
            '  • [${asset.bucket}] ${asset.name}${asset.strengthNote.isNotEmpty ? ' — ${asset.strengthNote}' : ''}',
          );
        }
        buf.writeln('');
      }

      buf.writeln('Milestones:');
      for (final m in project.milestones) {
        buf.writeln(
          '  • ${m.title}: ${m.currentCount} / ${m.targetCount} ${m.metricLabel}',
        );
      }

      buf
        ..writeln('')
        ..writeln('Community Steward & Sustainability Charter:');
      if (project.stewardName.trim().isNotEmpty) {
        buf.writeln(
          '  • Steward: ${project.stewardName.trim()}${project.stewardRole.trim().isNotEmpty ? ' (${project.stewardRole.trim()})' : ''}${project.stewardOrg.trim().isNotEmpty ? ' — ${project.stewardOrg.trim()}' : ''}${project.stewardEmail.trim().isNotEmpty ? ' • ${project.stewardEmail.trim()}' : ''}',
        );
      } else {
        buf.writeln('  • Steward: Not assigned yet');
      }
      if (project.handoffPlan.trim().isNotEmpty) {
        buf.writeln('  • Handoff Plan: ${project.handoffPlan.trim()}');
      }
      buf.writeln(
        '  • Handoff Status: ${project.handoffCompleted ? 'Completed' : 'In Progress'}',
      );

      if (project.advisorName.trim().isNotEmpty) {
        buf
          ..writeln('')
          ..writeln(
            'Educator / Guidance Counselor: ${project.advisorName.trim()}${project.advisorRole.trim().isNotEmpty ? ' (${project.advisorRole.trim()})' : ''}${project.advisorEmail.trim().isNotEmpty ? ' • ${project.advisorEmail.trim()}' : ''}',
          );
      }

      final completedLabs = ConceptCardCatalog.all
          .where((c) => project.isConceptSaved(c.id))
          .map((c) => '${c.moduleBadge}: ${c.title}')
          .toList();
      buf
        ..writeln('')
        ..writeln(
          'Completed Curriculum Labs: ${completedLabs.isEmpty ? 'In progress' : completedLabs.join(' | ')}',
        )
        ..writeln('')
        ..writeln('Timestamped Milestone Check-Ins (${checkIns.length}):');
      for (final c in checkIns) {
        buf.writeln(
          '  • ${DateFormat.yMMMd().format(c.date)} — ${c.title} (${c.hoursLogged.toStringAsFixed(1)}h, ${c.category})',
        );
        if (c.listeningPartner.trim().isNotEmpty) {
          buf.writeln('    Engaged: ${c.listeningPartner.trim()}');
        }
        if (c.evidenceNote.trim().isNotEmpty) {
          buf.writeln('    Evidence: ${c.evidenceNote.trim()}');
        }
      }
      buf
        ..writeln('')
        ..writeln('Advisor / Community Steward Sign-Off:')
        ..writeln(
          '  Community Steward (${project.stewardName.isNotEmpty ? project.stewardName : project.partnerOrg}): ______________________   Date: __________',
        )
        ..writeln(
          '  School Advisor / Counselor (${project.advisorName.isNotEmpty ? project.advisorName : 'School Advisor'}): ______________________   Date: __________',
        );
    }

    return buf.toString().trimRight();
  }

  String buildStewardHandoffBrief(
    UserProfile user,
    ServiceProject? project,
    List<MilestoneCheckIn> checkIns,
  ) {
    final totalHours =
        checkIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);
    final buf = StringBuffer()
      ..writeln('COMMUNITY STEWARD HANDOFF BRIEF')
      ..writeln(
        'Prepared By: ${user.fullName} (Class of ${user.targetTransitionYear} • ${user.serviceTrack})',
      );

    if (project == null) {
      buf.writeln(
        'Select or create an active service project to assemble your operational Steward Handoff Brief.',
      );
      return buf.toString().trimRight();
    }

    final stewardLabel = project.stewardName.trim().isNotEmpty
        ? '${project.stewardName.trim()}${project.stewardRole.trim().isNotEmpty ? ' (${project.stewardRole.trim()})' : ''}${project.stewardOrg.trim().isNotEmpty ? ' — ${project.stewardOrg.trim()}' : ''}${project.stewardEmail.trim().isNotEmpty ? ' • ${project.stewardEmail.trim()}' : ''}'
        : 'Not assigned yet (add a Community Steward on Project Overview & Charter)';

    buf
      ..writeln('Prepared For Community Steward: $stewardLabel')
      ..writeln('')
      ..writeln('1. Project Overview & Community Need')
      ..writeln('  • Project: ${project.title}')
      ..writeln('  • Partner Organization / Site: ${project.partnerOrg}')
      ..writeln(
        '  • Service Term: ${DateFormat.yMMMd().format(project.startDate)} – ${DateFormat.yMMMd().format(project.endDate)}',
      )
      ..writeln(
        '  • Documented Effort: ${totalHours.toStringAsFixed(1)} / ${project.targetHours.toStringAsFixed(0)} hrs across ${checkIns.length} check-ins',
      )
      ..writeln(
        '  • Community Need Addressed: ${project.communityNeed.trim().isNotEmpty ? project.communityNeed.trim() : 'Not entered yet.'}',
      )
      ..writeln('')
      ..writeln(
        '2. 5-Bucket Mapped ABCD Community Assets (${project.mappedAssets.length})',
      );

    if (project.mappedAssets.isEmpty) {
      buf.writeln('  • No ABCD community assets mapped yet.');
    } else {
      for (final asset in project.mappedAssets) {
        buf.writeln(
          '  • [${asset.bucket}] ${asset.name}${asset.strengthNote.trim().isNotEmpty ? ' — ${asset.strengthNote.trim()}' : ''}',
        );
      }
    }

    final contacts = <String>{};
    for (final c in checkIns) {
      final partner = c.listeningPartner.trim();
      if (partner.isNotEmpty) {
        contacts.add(partner);
      }
    }
    buf
      ..writeln('')
      ..writeln('3. Key Community Contacts & Listening Partners');
    if (contacts.isEmpty) {
      buf.writeln('  • No check-in listening contacts logged yet.');
    } else {
      for (final contact in contacts) {
        buf.writeln('  • $contact');
      }
    }
    if (project.advisorName.trim().isNotEmpty) {
      buf.writeln(
        '  • School Advisor / Counselor: ${project.advisorName.trim()}${project.advisorRole.trim().isNotEmpty ? ' (${project.advisorRole.trim()})' : ''}${project.advisorEmail.trim().isNotEmpty ? ' • ${project.advisorEmail.trim()}' : ''}',
      );
    }

    final evidenceEntries = checkIns
        .where((c) => c.evidenceNote.trim().isNotEmpty)
        .toList();
    buf
      ..writeln('')
      ..writeln('4. Milestone Status & Documented Outputs');
    if (project.milestones.isEmpty) {
      buf.writeln('  • Milestones: None added yet.');
    } else {
      for (final m in project.milestones) {
        buf.writeln(
          '  • ${m.title}: ${m.currentCount} / ${m.targetCount} ${m.metricLabel}',
        );
      }
    }
    if (evidenceEntries.isNotEmpty) {
      buf.writeln('  Documented Outputs & Assets Produced:');
      for (final c in evidenceEntries) {
        buf.writeln(
          '  • ${DateFormat.yMMMd().format(c.date)} — ${c.evidenceNote.trim()} (${c.title})',
        );
      }
    }

    final stage4 = project.responsesForConcept(ConceptCardCatalog.stage4Sustain);
    buf
      ..writeln('')
      ..writeln('5. Sustainability & Continuity Handoff Plan')
      ..writeln(
        '  • Continuity Handoff Plan: ${project.handoffPlan.trim().isNotEmpty ? project.handoffPlan.trim() : 'Not documented yet.'}',
      )
      ..writeln(
        '  • Handoff Status: ${project.handoffCompleted ? 'Completed & Transitioned' : 'In Progress'}',
      );
    if ((stage4['post_grad_active'] ?? '').trim().isNotEmpty) {
      buf.writeln(
        '  • What Remains Active: ${stage4['post_grad_active']!.trim()}',
      );
    }
    if ((stage4['pivot_lesson'] ?? '').trim().isNotEmpty) {
      buf.writeln(
        '  • Operational Pivot / Lesson Learned: ${stage4['pivot_lesson']!.trim()}',
      );
    }
    if ((stage4['presentation_takeaway'] ?? '').trim().isNotEmpty) {
      buf.writeln(
        '  • Core Takeaway: ${stage4['presentation_takeaway']!.trim()}',
      );
    }

    buf
      ..writeln('')
      ..writeln('6. Steward Continuity Acknowledgment')
      ..writeln(
        '  Student Lead (${user.fullName}): ______________________   Date: __________',
      )
      ..writeln(
        '  Community Steward (${project.stewardName.trim().isNotEmpty ? project.stewardName.trim() : project.partnerOrg}): ______________________   Date: __________',
      );

    return buf.toString().trimRight();
  }
}
