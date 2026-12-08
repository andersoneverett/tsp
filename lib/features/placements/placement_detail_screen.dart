import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class PlacementDetailScreen extends StatefulWidget {
  const PlacementDetailScreen({super.key, required this.placementId});

  final String placementId;

  @override
  State<PlacementDetailScreen> createState() => _PlacementDetailScreenState();
}

class _PlacementDetailScreenState extends State<PlacementDetailScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final placement = state.placementById(widget.placementId);
    final theme = Theme.of(context);

    if (placement == null) {
      return Center(
        child: TspCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Placement not found.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/placements'),
                child: const Text('Back to Directory'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => context.go('/placements'),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Back to Placements'),
              ),
              const SizedBox(height: 8),
              TspCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusPill(status: placement.status),
                        const SizedBox(width: 10),
                        Text(
                          placement.programCohort,
                          style: theme.textTheme.bodySmall,
                        ),
                        const Spacer(),
                        if (state.isSupervisorView &&
                            placement.status == 'pending')
                          FilledButton.icon(
                            onPressed: () {
                              state.approvePlacement(placement.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Placement approved!'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Approve Placement'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(placement.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      placement.partnerOrg,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tab in const [
                          (0, 'General Overview'),
                          (1, 'Capacity Building'),
                          (2, 'Service Objectives'),
                        ])
                          ChoiceChip(
                            label: Text(tab.$2),
                            selected: _selectedTab == tab.$1,
                            onSelected: (_) =>
                                setState(() => _selectedTab = tab.$1),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_selectedTab == 0) _OverviewTab(placement: placement),
              if (_selectedTab == 1) _CapacityBuildingTab(placement: placement),
              if (_selectedTab == 2)
                _ServiceObjectivesTab(
                  placement: placement,
                  onBreakDownAi: (obj) {
                    state.openCopilotWithPrompt(
                      'Break down this Service Objective into a week-by-week action checklist: "${obj.title}" (${obj.cumulativeValue}/${obj.targetValue} ${obj.metricLabel}).',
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

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.placement});

  final Placement placement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Position & Assignment Details', style: theme.textTheme.titleLarge),
          const SizedBox(height: 14),
          Wrap(
            spacing: 24,
            runSpacing: 14,
            children: [
              _DetailItem(label: 'Assigned Member', value: placement.memberName),
              _DetailItem(
                label: 'Site Supervisor',
                value: placement.supervisorName,
              ),
              _DetailItem(label: 'Partner Org', value: placement.partnerOrg),
              _DetailItem(label: 'Cohort', value: placement.programCohort),
              _DetailItem(
                label: 'Service Term',
                value:
                    '${DateFormat.yMMMd().format(placement.startDate)} – ${DateFormat.yMMMd().format(placement.endDate)}',
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text('Issue Areas', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final area in placement.issueAreas) Chip(label: Text(area)),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () => context.go('/timelogs'),
                icon: const Icon(Icons.schedule_outlined, size: 18),
                label: const Text('Open Time Logs'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go('/reflections'),
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: const Text('Open Monthly Reflections'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CapacityBuildingTab extends StatelessWidget {
  const _CapacityBuildingTab({required this.placement});

  final Placement placement;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _NarrativeBlock(
          icon: Icons.flag_outlined,
          accent: AppColors.primary,
          title: 'Partner Organization Mission',
          body: placement.mission,
        ),
        const SizedBox(height: 14),
        _NarrativeBlock(
          icon: Icons.groups_outlined,
          accent: AppColors.secondary,
          title: 'How Member Activities Serve the Community',
          body: placement.communityBenefit,
        ),
        const SizedBox(height: 14),
        _NarrativeBlock(
          icon: Icons.trending_up_rounded,
          accent: AppColors.tertiary,
          title: 'Expected Sustainable Outcomes',
          body: placement.expectedOutcomes,
        ),
      ],
    );
  }
}

class _ServiceObjectivesTab extends StatelessWidget {
  const _ServiceObjectivesTab({
    required this.placement,
    required this.onBreakDownAi,
  });

  final Placement placement;
  final ValueChanged<ServiceObjective> onBreakDownAi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final obj in placement.objectives) ...[
          TspCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(obj.title, style: theme.textTheme.titleLarge),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withAlpha(24),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${obj.cumulativeValue} / ${obj.targetValue} ${obj.metricLabel}',
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(obj.description, style: theme.textTheme.bodyMedium),
                if (obj.metricDetails != null) ...[
                  const SizedBox(height: 6),
                  Text(obj.metricDetails!, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: obj.progress,
                          minHeight: 10,
                          backgroundColor:
                              theme.colorScheme.primary.withAlpha(28),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${(obj.progress * 100).round()}%',
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => onBreakDownAi(obj),
                  icon: const Icon(Icons.auto_awesome, size: 17),
                  label: const Text('Break into Weekly Steps with AI'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 210,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}

class _NarrativeBlock extends StatelessWidget {
  const _NarrativeBlock({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: 8),
              Text(title, style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 10),
          Text(body, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
