import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/a11y_helpers.dart';
import '../../core/widgets/concept_card_widget.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final user = state.currentUser;
    final project = state.activeProject;
    final totalHours =
        project != null ? state.totalHoursForProject(project.id) : 0.0;
    final hoursProgress = project != null && project.targetHours > 0
        ? (totalHours / project.targetHours).clamp(0.0, 1.0)
        : 0.0;
    final checkIns = project != null
        ? state.checkInsForProject(project.id)
        : state.checkIns;

    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final greetingTextScale = textScale;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Youth Hero Card
              TspCard(
                color: const Color(0xFFEFF7FF),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 660;
                    final greeting = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            Semantics(
                              header: true,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Hey ${user.firstName}',
                                      style: theme.textTheme.headlineMedium,
                                    ),
                                  ),
                                  const ExcludeSemantics(
                                    child: Text(
                                      ' 👋',
                                      style: TextStyle(fontSize: 24),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text(
                                user.serviceTrack,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Chip(
                              label: Text(
                                'Class of ${user.targetTransitionYear}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          project != null
                              ? '${project.title} • ${project.partnerOrg}'
                              : 'Create a Service Project to start your 4-Stage ABCD pathway',
                          style: theme.textTheme.bodyLarge,
                        ),
                        if (user.careerCollegeGoals.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Goal: ${user.careerCollegeGoals}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: () => context.go('/checkins'),
                              icon: const Icon(
                                Icons.fact_check_outlined,
                                size: 18,
                              ),
                              label: const Text('Log Milestone Check-In'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go('/artifacts'),
                              icon: const Icon(
                                Icons.description_outlined,
                                size: 18,
                              ),
                              label: const Text('Career & College Artifacts'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go(
                                project != null
                                    ? '/projects/${project.id}?tab=1'
                                    : '/projects',
                              ),
                              icon: const Icon(
                                Icons.map_outlined,
                                size: 18,
                              ),
                              label: const Text('5-Bucket Asset Map'),
                            ),
                          ],
                        ),
                      ],
                    );

                    final rings = Wrap(
                      spacing: 18,
                      runSpacing: 12,
                      children: [
                        _HeroMetricRing(
                          progress: hoursProgress,
                          color: AppColors.primary,
                          title: 'Hours Logged',
                          subtitle: project != null
                              ? '${totalHours.toStringAsFixed(1)}/${project.targetHours.toStringAsFixed(0)}h'
                              : '0h',
                        ),
                        _HeroMetricRing(
                          progress: project?.milestoneProgress ?? 0,
                          color: AppColors.secondary,
                          title: 'Milestones',
                          subtitle: project != null
                              ? '${(project.milestoneProgress * 100).round()}% done'
                              : '0%',
                        ),
                      ],
                    );

                    if (isNarrow || greetingTextScale > 1.35) {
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
              const SizedBox(height: 20),

              // 4-Stage ABCD Curriculum Tracker
              TspCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        TspHeading(
                          '4-Stage ABCD Curriculum Tracker (Modules 1–11)',
                          style: theme.textTheme.titleMedium,
                        ),
                        if (project != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.civicGold,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.lightText,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              'Active: Stage ${project.currentStage} of 4',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.lightText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 860
                            ? 4
                            : constraints.maxWidth >= 560
                                ? 2
                                : 1;
                        const spacing = 10.0;
                        final itemWidth =
                            (constraints.maxWidth - spacing * (columns - 1)) /
                                columns;
                        final currentStage = project?.currentStage ?? 1;
                        final mappedCount = project?.mappedAssets.length ?? 0;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            SizedBox(
                              width: itemWidth,
                              child: _StageTile(
                                step: '1',
                                title: 'Stage 1: Foundation',
                                detail:
                                    'Modules 1–2 • ABCD Mindset & Personal Narrative',
                                isComplete: project?.isStage1Complete ?? false,
                                isActive: currentStage == 1,
                                onTap: () => context.go(
                                  project != null
                                      ? '/projects/${project.id}?tab=3'
                                      : '/projects',
                                ),
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: _StageTile(
                                step: '2',
                                title: 'Stage 2: 5-Asset Map',
                                detail:
                                    'Modules 4, 5 & 7 • $mappedCount/5 local assets mapped',
                                isComplete: project?.isStage2Complete ?? false,
                                isActive: currentStage == 2,
                                onTap: () => context.go(
                                  project != null
                                      ? '/projects/${project.id}?tab=1'
                                      : '/projects',
                                ),
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: _StageTile(
                                step: '3',
                                title: 'Stage 3: Steward Charter',
                                detail:
                                    'Modules 3, 6, 8–9 • Steward & Advisor charter',
                                isComplete: project?.isStage3Complete ?? false,
                                isActive: currentStage == 3,
                                onTap: () => context.go(
                                  project != null
                                      ? '/projects/${project.id}?tab=0'
                                      : '/projects',
                                ),
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: _StageTile(
                                step: '4',
                                title: 'Stage 4: Sustain & Present',
                                detail:
                                    'Modules 10–11 • Continuity & verified artifacts',
                                isComplete: project?.isStage4Complete ?? false,
                                isActive: currentStage == 4,
                                onTap: () => context.go('/artifacts'),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Recent Check-Ins + Quick-Reference ABCD Curriculum Labs
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 860;
                  final checkInsCard = _RecentCheckInsCard(
                    checkIns: checkIns,
                    onOpenCheckIns: () => context.go('/checkins'),
                  );
                  final conceptsCard = _QuickConceptsCard(project: project);

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: checkInsCard),
                        const SizedBox(width: 20),
                        Expanded(flex: 7, child: conceptsCard),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      checkInsCard,
                      const SizedBox(height: 20),
                      conceptsCard,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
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
    return MergeSemantics(
      child: Column(
        children: [
          ProgressRing(
            progress: progress,
            size: 68,
            color: color,
            semanticLabel: title,
          ),
          const SizedBox(height: 6),
          Text(title, style: theme.textTheme.labelLarge),
          Text(subtitle, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.step,
    required this.title,
    required this.detail,
    required this.isComplete,
    required this.isActive,
    required this.onTap,
  });

  final String step;
  final String title;
  final String detail;
  final bool isComplete;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusWord = isComplete
        ? 'completed'
        : isActive
            ? 'current next step'
            : 'not started';

    return Semantics(
      button: true,
      selected: isActive,
      label: '$title, $statusWord. $detail',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isComplete
                  ? const Color(0xFFF0FDFA)
                  : isActive
                      ? const Color(0xFFFFFBEB)
                      : AppColors.warmPaper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.lightText,
                width: isActive ? 2.2 : 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: isComplete
                          ? AppColors.secondary
                          : isActive
                              ? AppColors.civicGold
                              : AppColors.brandBlue,
                      child: Text(
                        step,
                        style: TextStyle(
                          color: isComplete ? Colors.white : AppColors.lightText,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (isComplete)
                      const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: AppColors.secondary,
                      )
                    else if (isActive)
                      const Text(
                        'NEXT',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.lightText,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(detail, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentCheckInsCard extends StatelessWidget {
  const _RecentCheckInsCard({
    required this.checkIns,
    required this.onOpenCheckIns,
  });

  final List<MilestoneCheckIn> checkIns;
  final VoidCallback onOpenCheckIns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recent = checkIns.take(4).toList();

    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              TspHeading(
                'Recent Milestone Check-Ins',
                style: theme.textTheme.titleLarge,
              ),
              TextButton(
                onPressed: onOpenCheckIns,
                child: const Text('All Check-Ins'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            const Text('No check-ins logged yet.')
          else
            for (var i = 0; i < recent.length; i++) ...[
              if (i > 0) const Divider(height: 18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        DateFormat.MMMd().format(recent[i].date),
                        style: theme.textTheme.bodySmall,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandBlue.withAlpha(42),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${recent[i].hoursLogged.toStringAsFixed(1)}h • ${recent[i].category}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.lightText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(recent[i].title, style: theme.textTheme.titleSmall),
                  if (recent[i].stakeholderInsight.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      recent[i].stakeholderInsight,
                      style: theme.textTheme.bodySmall,
                      maxLines:
                          (MediaQuery.textScalerOf(context).scale(14) / 14) > 1.3
                              ? 5
                              : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ],
        ],
      ),
    );
  }
}

class _QuickConceptsCard extends StatelessWidget {
  const _QuickConceptsCard({required this.project});

  final ServiceProject? project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TspHeading(
            '4-Stage ABCD Curriculum Labs (Modules 1–11)',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Open any stage to complete the quick lesson, self-check scenario, and auto-saving project prompts.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (project == null)
            const Text('Create a project in Scope to start the 4-stage labs.')
          else
            for (var i = 0; i < ConceptCardCatalog.all.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              EmbeddedConceptCard(
                concept: ConceptCardCatalog.all[i],
                project: project!,
              ),
            ],
        ],
      ),
    );
  }
}
