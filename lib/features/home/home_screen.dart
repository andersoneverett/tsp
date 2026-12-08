import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';
import 'profile_security_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: state.isSupervisorView
              ? _SupervisorDashboard(state: state)
              : _MemberDashboard(state: state),
        ),
      ),
    );
  }
}

class _MemberDashboard extends StatelessWidget {
  const _MemberDashboard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placement = state.primaryMemberPlacement;
    final activeLog = state.selectedTimeLog;
    final upNext = state.upNextActions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero card
        TspCard(
          color: AppColors.primary.withAlpha(14),
          borderColor: AppColors.primary.withAlpha(55),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 620;
              final greeting = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      Text(
                        'Hey ${state.currentUser.firstName} 👋',
                        style: theme.textTheme.headlineMedium,
                      ),
                      if (state.currentUser.pronouns != null &&
                          state.currentUser.pronouns!.isNotEmpty)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            state.currentUser.pronouns!,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    placement != null
                        ? '${placement.title} • ${placement.partnerOrg}'
                        : 'Youth Service Participant',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => context.go('/timelogs'),
                        icon: const Icon(Icons.add_alarm_outlined, size: 18),
                        label: const Text('Log Today’s Hours'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => state.openCopilotWithPrompt(
                          'Turn my rough notes into an MSR reflection draft',
                        ),
                        icon: const Icon(Icons.auto_awesome, size: 18),
                        label: const Text('Brainstorm with AI'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => ProfileSecurityDrawer.show(context),
                        icon: const Icon(Icons.manage_accounts_outlined, size: 18),
                        label: const Text('Profile & MFA'),
                      ),
                    ],
                  ),
                ],
              );

              final rings = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HeroMetricRing(
                    progress: activeLog?.commitmentPercent ?? 0.45,
                    color: AppColors.primary,
                    title: 'Service Hours',
                    subtitle: activeLog != null
                        ? '${activeLog.cumulativeTotal.toStringAsFixed(0)}/${activeLog.targetCommitmentHours.toStringAsFixed(0)}h'
                        : '0h',
                  ),
                  const SizedBox(width: 18),
                  _HeroMetricRing(
                    progress: state.overallLearningProgress,
                    color: AppColors.secondary,
                    title: 'E-Learning',
                    subtitle:
                        '${(state.overallLearningProgress * 100).round()}% done',
                  ),
                ],
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    greeting,
                    const SizedBox(height: 20),
                    rings,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: greeting),
                  const SizedBox(width: 24),
                  rings,
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // Up Next Action Cards
        Row(
          children: [
            Text('Up Next for You', style: theme.textTheme.titleLarge),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withAlpha(24),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${upNext.length}',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 4
                : constraints.maxWidth >= 560
                    ? 2
                    : 1;
            const spacing = 12.0;
            final cardWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final action in upNext)
                  SizedBox(
                    width: cardWidth,
                    child: _UpNextCard(
                      action: action,
                      onTap: () {
                        if (action.actionType == 'profile') {
                          ProfileSecurityDrawer.show(context);
                        } else {
                          context.go(action.route);
                        }
                      },
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        // Objectives Snapshot + Announcements
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 860;
            final objectivesSection = _ObjectivesSnapshotCard(
              placement: placement,
            );
            final feedSection = _CohortUpdatesFeed(
              announcements: state.announcements,
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: objectivesSection),
                  const SizedBox(width: 20),
                  Expanded(flex: 7, child: feedSection),
                ],
              );
            }
            return Column(
              children: [
                objectivesSection,
                const SizedBox(height: 20),
                feedSection,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SupervisorDashboard extends StatelessWidget {
  const _SupervisorDashboard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendingLogs = state.pendingTimeLogApprovals;
    final pendingMsrs = state.pendingReflectionApprovals;
    final pendingPlacements = state.pendingPlacementApprovals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TspCard(
          color: AppColors.secondary.withAlpha(16),
          borderColor: AppColors.secondary.withAlpha(65),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Supervisor Cockpit — ${state.currentUser.fullName}',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Review cohort time logs, approve Monthly Reflections, monitor E-Learning milestones, and generate 30-second AI review briefs.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => state.openCopilotWithPrompt(
                            'Generate a 30-second Supervisor review brief',
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: const Text('Generate 30-Sec AI Brief'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/placements'),
                          icon: const Icon(Icons.work_outline, size: 18),
                          label: const Text('Cohort Placements'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // KPI Row
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _SupervisorStatPill(
              label: 'Pending Time Logs',
              value: '${pendingLogs.length}',
              color: AppColors.warning,
              icon: Icons.schedule_rounded,
            ),
            _SupervisorStatPill(
              label: 'Pending Reflections',
              value: '${pendingMsrs.length}',
              color: AppColors.info,
              icon: Icons.menu_book_rounded,
            ),
            _SupervisorStatPill(
              label: 'Pending Placements',
              value: '${pendingPlacements.length}',
              color: AppColors.tertiary,
              icon: Icons.assignment_late_outlined,
            ),
            _SupervisorStatPill(
              label: 'Cohort E-Learning',
              value: '${(state.overallLearningProgress * 100).round()}%',
              color: AppColors.success,
              icon: Icons.school_rounded,
            ),
          ],
        ),
        const SizedBox(height: 24),

        Text('Pending Approvals Queue', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),

        if (pendingLogs.isEmpty &&
            pendingMsrs.isEmpty &&
            pendingPlacements.isEmpty)
          const TspCard(
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, color: AppColors.success),
                SizedBox(width: 12),
                Text('All caught up! No pending approvals right now.'),
              ],
            ),
          ),

        for (final log in pendingLogs) ...[
          TspCard(
            child: _ApprovalQueueLayout(
              info: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      StatusPill(
                        status: log.status,
                        labelOverride: 'Time Log • Submitted',
                        compact: true,
                      ),
                      Text(
                        '${DateFormat.MMMd().format(log.startDate)}–${DateFormat.MMMd().format(log.endDate)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${log.memberName} — ${log.positionTitle}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${log.periodTotal.toStringAsFixed(1)} hrs this period • '
                    '${log.cumulativeTotal.toStringAsFixed(1)}/${log.targetCommitmentHours.toStringAsFixed(0)} cumulative • '
                    '${log.lateCount} late / ${log.absentCount} absent',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              actions: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      state.selectTimeLogPeriod(log.id);
                      context.go('/timelogs');
                    },
                    child: const Text('Inspect'),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      state.approveTimeLog(log.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Approved ${log.memberName}’s time log.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Approve'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        for (final msr in pendingMsrs) ...[
          TspCard(
            child: _ApprovalQueueLayout(
              info: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      StatusPill(
                        status: msr.status,
                        labelOverride: 'MSR • Awaiting Sign-Off',
                        compact: true,
                      ),
                      Text(msr.periodLabel, style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${msr.memberName} — ${msr.periodLabel} Reflection',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${msr.communityMembersMobilized} community members mobilized • '
                    'Pathway goal: ${msr.pathways.goal}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              actions: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      state.selectReflection(msr.id);
                      state.openCopilotWithPrompt(
                        'Generate a 30-second Supervisor review brief for ${msr.memberName}',
                      );
                    },
                    icon: const Icon(Icons.auto_awesome, size: 16),
                    label: const Text('AI Brief'),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      state.selectReflection(msr.id);
                      context.go('/reflections');
                    },
                    child: const Text('Review'),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      state.approveReflection(
                        msr.id,
                        feedback:
                            'Great community momentum and thoughtful reflection!',
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Signed off on ${msr.memberName}’s ${msr.periodLabel} MSR.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.verified_outlined, size: 18),
                    label: const Text('Sign Off'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        for (final plc in pendingPlacements) ...[
          TspCard(
            child: _ApprovalQueueLayout(
              info: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StatusPill(
                    status: 'pending',
                    labelOverride: 'Placement • Pending Approval',
                    compact: true,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${plc.memberName} — ${plc.title}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${plc.partnerOrg} • ${plc.programCohort}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              actions: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => context.go('/placements/${plc.id}'),
                    child: const Text('Details'),
                  ),
                  FilledButton(
                    onPressed: () {
                      state.approvePlacement(plc.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Approved ${plc.memberName} placement.'),
                        ),
                      );
                    },
                    child: const Text('Approve Site'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        const SizedBox(height: 16),
        _CohortUpdatesFeed(announcements: state.announcements),
      ],
    );
  }
}

class _HeroMetricRing extends StatelessWidget {
  const _HeroMetricRing({
    required this.progress,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final double progress;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        ProgressRing(progress: progress, size: 68, color: color),
        const SizedBox(height: 6),
        Text(title, style: theme.textTheme.labelLarge),
        Text(subtitle, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _UpNextCard extends StatelessWidget {
  const _UpNextCard({required this.action, required this.onTap});

  final UpNextAction action;
  final VoidCallback onTap;

  IconData _iconFor(String type) {
    switch (type) {
      case 'timelog':
        return Icons.schedule_rounded;
      case 'reflection':
        return Icons.menu_book_rounded;
      case 'learning':
        return Icons.school_rounded;
      case 'profile':
      default:
        return Icons.verified_user_outlined;
    }
  }

  Color _colorFor(String type) {
    switch (type) {
      case 'timelog':
        return AppColors.primary;
      case 'reflection':
        return AppColors.tertiary;
      case 'learning':
        return AppColors.secondary;
      case 'profile':
      default:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _colorFor(action.actionType);

    return TspCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withAlpha(28),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_iconFor(action.actionType), color: accent, size: 18),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (action.isUrgent ? AppColors.warning : accent)
                      .withAlpha(24),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  action.dueLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: action.isUrgent ? AppColors.warning : accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            action.title,
            style: theme.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            action.subtitle,
            style: theme.textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ObjectivesSnapshotCard extends StatelessWidget {
  const _ObjectivesSnapshotCard({required this.placement});

  final Placement? placement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final objectives = placement?.objectives ?? const <ServiceObjective>[];

    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Service Objectives Pulse',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              if (placement != null)
                TextButton(
                  onPressed: () => context.go('/placements/${placement!.id}'),
                  child: const Text('View Placement'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (objectives.isEmpty)
            const Text('No active service objectives found.')
          else
            for (final obj in objectives) ...[
              Text(obj.title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: obj.progress,
                        minHeight: 8,
                        backgroundColor: theme.colorScheme.primary.withAlpha(28),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${obj.cumulativeValue}/${obj.targetValue}',
                    style: theme.textTheme.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _CohortUpdatesFeed extends StatelessWidget {
  const _CohortUpdatesFeed({required this.announcements});

  final List<CohortAnnouncement> announcements;

  void _showAnnouncementSheet(
    BuildContext context,
    CohortAnnouncement item,
  ) {
    final state = AppStateScope.read(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        final theme = Theme.of(sheetCtx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusPill(
                    status: 'submitted',
                    labelOverride: item.category,
                    compact: true,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat.yMMMd().format(item.publishedAt),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(item.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('Posted by ${item.author}', style: theme.textTheme.bodySmall),
              const SizedBox(height: 14),
              Text(item.fullBody, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 20),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetCtx).pop();
                      state.openCopilotWithPrompt(
                        'Help me act on this announcement: ${item.title}',
                      );
                    },
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Ask Copilot'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    child: const Text('Got it'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cohort Updates & Spotlights',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < announcements.length; i++) ...[
            if (i > 0) const Divider(height: 22),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showAnnouncementSheet(context, announcements[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withAlpha(24),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            announcements[i].category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat.MMMd().format(announcements[i].publishedAt),
                          style: theme.textTheme.bodySmall,
                        ),
                        const Spacer(),
                        Text(
                          'Read More →',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      announcements[i].title,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      announcements[i].summary,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SupervisorStatPill extends StatelessWidget {
  const _SupervisorStatPill({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 240,
      child: TspCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.headlineSmall),
                Text(label, style: theme.textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ApprovalQueueLayout extends StatelessWidget {
  const _ApprovalQueueLayout({
    required this.info,
    required this.actions,
  });

  final Widget info;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              info,
              const SizedBox(height: 12),
              actions,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: info),
            const SizedBox(width: 14),
            actions,
          ],
        );
      },
    );
  }
}
