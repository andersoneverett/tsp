import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Youth Hero Card
              TspCard(
                color: AppColors.brandBlue.withAlpha(22),
                borderColor: AppColors.brandBlue.withAlpha(90),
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
                            Text(
                              'Hey ${user.firstName} 👋',
                              style: theme.textTheme.headlineMedium,
                            ),
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                user.serviceTrack,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                'Target ${user.targetTransitionYear}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          project != null
                              ? '${project.title} • ${project.partnerOrg}'
                              : 'Create a Service Project to start scoping your work',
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
                              label: const Text('Generate Career Artifacts'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go('/projects'),
                              icon: const Icon(
                                Icons.lightbulb_outline,
                                size: 18,
                              ),
                              label: const Text('Scope & Concept Cards'),
                            ),
                          ],
                        ),
                      ],
                    );

                    final rings = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _HeroMetricRing(
                          progress: hoursProgress,
                          color: AppColors.primary,
                          title: 'Hours Logged',
                          subtitle: project != null
                              ? '${totalHours.toStringAsFixed(1)}/${project.targetHours.toStringAsFixed(0)}h'
                              : '0h',
                        ),
                        const SizedBox(width: 18),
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
              const SizedBox(height: 20),

              // 3-Stage Core Loop Strip
              TspCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your 3-Stage Service-to-Career Loop',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 760 ? 3 : 1;
                        const spacing = 10.0;
                        final itemWidth =
                            (constraints.maxWidth - spacing * (columns - 1)) /
                                columns;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            SizedBox(
                              width: itemWidth,
                              child: _StageTile(
                                step: '1',
                                title: 'Scope & Ideate',
                                detail:
                                    'Define the community need, milestones & Asset Mapping / Design Thinking prompts',
                                onTap: () => context.go('/projects'),
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: _StageTile(
                                step: '2',
                                title: 'Log & Reflect Check-Ins',
                                detail:
                                    'Log hours + Stakeholder Listening & Impact Reflection insights',
                                onTap: () => context.go('/checkins'),
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: _StageTile(
                                step: '3',
                                title: 'Career & College Artifacts',
                                detail:
                                    'Synthesize resume bullets, Common App essays & civic portfolio',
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

              // Recent Check-Ins + Quick-Reference Concept Cards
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

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.step,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final String step;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: AppColors.primary,
              child: Text(
                step,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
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
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent Milestone Check-Ins',
                  style: theme.textTheme.titleLarge,
                ),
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
                          color: AppColors.brandBlue.withAlpha(28),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${recent[i].hoursLogged.toStringAsFixed(1)}h • ${recent[i].category}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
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
                      maxLines: 2,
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
          Text(
            'Embedded Concept Cards (Playbooks)',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap any card to read the 60–90 sec playbook and save answers directly onto your active project.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (project == null)
            const Text('Create a project in Scope to save Concept Card notes.')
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
