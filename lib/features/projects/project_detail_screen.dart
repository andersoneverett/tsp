import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/concept_card_widget.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  int _selectedTab = 0;

  Future<void> _addMilestoneDialog(
    BuildContext context,
    AppState state,
    ServiceProject project,
  ) async {
    final milestone = await showDialog<ProjectMilestone>(
      context: context,
      builder: (_) => const _AddMilestoneDialog(),
    );

    if (milestone != null) {
      state.updateProject(
        project.copyWith(milestones: [...project.milestones, milestone]),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final project = state.projectById(widget.projectId);
    final theme = Theme.of(context);

    if (project == null) {
      return Center(
        child: TspCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Project not found.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/projects'),
                child: const Text('Back to Scope'),
              ),
            ],
          ),
        ),
      );
    }

    final loggedHours = state.totalHoursForProject(project.id);
    final ideateConcepts = ConceptCardCatalog.byStage('ideate');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => context.go('/projects'),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Back to Scope & Projects'),
              ),
              const SizedBox(height: 8),
              TspCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusPill(
                          status: project.status == 'active'
                              ? 'in_progress'
                              : 'completed',
                          labelOverride: project.status == 'active'
                              ? 'Active'
                              : 'Completed',
                        ),
                        Text(
                          project.serviceTrack,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(project.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      '${project.partnerOrg} • ${loggedHours.toStringAsFixed(1)} / ${project.targetHours.toStringAsFixed(0)} hrs logged',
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
                          (0, 'Overview & Need'),
                          (1, 'Milestones'),
                          (2, 'All 4 Concept Cards'),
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

              if (_selectedTab == 0) ...[
                TspCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Community Need', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        project.communityNeed,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 24,
                        runSpacing: 12,
                        children: [
                          _MetaItem(
                            label: 'Service Track',
                            value: project.serviceTrack,
                          ),
                          _MetaItem(
                            label: 'Partner / Site',
                            value: project.partnerOrg,
                          ),
                          _MetaItem(
                            label: 'Term',
                            value:
                                '${DateFormat.yMMMd().format(project.startDate)} – ${DateFormat.yMMMd().format(project.endDate)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () {
                              state.selectProject(project.id);
                              context.go('/checkins');
                            },
                            icon: const Icon(Icons.fact_check_outlined, size: 18),
                            label: const Text('Log Milestone Check-In'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              state.selectProject(project.id);
                              context.go('/artifacts');
                            },
                            icon: const Icon(Icons.description_outlined, size: 18),
                            label: const Text('Generate Career Artifacts'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < ideateConcepts.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  EmbeddedConceptCard(
                    concept: ideateConcepts[i],
                    project: project,
                  ),
                ],
              ],

              if (_selectedTab == 1) ...[
                Row(
                  children: [
                    Text('Project Milestones', style: theme.textTheme.titleLarge),
                    const Spacer(),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          _addMilestoneDialog(context, state, project),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Milestone'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final m in project.milestones) ...[
                  TspCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.title,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '${m.currentCount} / ${m.targetCount} ${m.metricLabel}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: m.progress,
                            minHeight: 9,
                            backgroundColor:
                                theme.colorScheme.primary.withAlpha(28),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],

              if (_selectedTab == 2) ...[
                for (var i = 0; i < ConceptCardCatalog.all.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  EmbeddedConceptCard(
                    concept: ConceptCardCatalog.all[i],
                    project: project,
                    initiallyExpanded: i == 0,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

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

class _AddMilestoneDialog extends StatefulWidget {
  const _AddMilestoneDialog();

  @override
  State<_AddMilestoneDialog> createState() => _AddMilestoneDialogState();
}

class _AddMilestoneDialogState extends State<_AddMilestoneDialog> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _metricCtrl =
      TextEditingController(text: 'Participants');
  final TextEditingController _targetCtrl = TextEditingController(text: '10');

  @override
  void dispose() {
    _titleCtrl.dispose();
    _metricCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Project Milestone'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Milestone title',
                hintText: 'e.g., Run 5 neighborhood workshops',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _metricCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Metric label',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: _targetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Goal'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_titleCtrl.text.trim().isEmpty) return;
            Navigator.of(context).pop(
              ProjectMilestone(
                id: 'ms-${DateTime.now().millisecondsSinceEpoch}',
                title: _titleCtrl.text.trim(),
                metricLabel: _metricCtrl.text.trim().isEmpty
                    ? 'Outputs'
                    : _metricCtrl.text.trim(),
                targetCount: int.tryParse(_targetCtrl.text.trim()) ?? 10,
                currentCount: 0,
              ),
            );
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
