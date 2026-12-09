import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/concept_card_widget.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _statusFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ServiceProject> _filterProjects(List<ServiceProject> all) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return all.where((p) {
      if (_statusFilter != 'all' && p.status != _statusFilter) return false;
      if (q.isNotEmpty) {
        final hay =
            '${p.title} ${p.partnerOrg} ${p.communityNeed} ${p.serviceTrack} ${p.issueAreas.join(' ')}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _createProjectDialog(
    BuildContext context,
    AppState state,
  ) async {
    final created = await showDialog<ServiceProject>(
      context: context,
      builder: (_) => _CreateProjectDialog(
        userId: state.currentUser.id,
        initialTrack: state.currentUser.serviceTrack,
      ),
    );

    if (created != null) {
      state.createProject(created);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Created project "${created.title}"!'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final filtered = _filterProjects(state.projects);
    final activeProject = state.activeProject;
    final stage1Card = ConceptCardCatalog.byId(ConceptCardCatalog.stage1Foundation);
    final stage2Card = ConceptCardCatalog.byId(ConceptCardCatalog.stage2Assets);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stage 1 Header
              TspCard(
                color: const Color(0xFFEFF7FF),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stage 1: Scope & Ideate',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Define your community need, complete Stages 1–2 of the ABCD curriculum, and open any project for its 5-Bucket Asset Map and Steward Charter.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: () => _createProjectDialog(context, state),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Create Project'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Embedded Stages 1–2 ABCD Curriculum Labs on Active Project
              if (activeProject != null &&
                  stage1Card != null &&
                  stage2Card != null) ...[
                Text(
                  'Curriculum Labs (Stages 1 & 2) — ${activeProject.title}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 820;
                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: EmbeddedConceptCard(
                              concept: stage1Card,
                              project: activeProject,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: EmbeddedConceptCard(
                              concept: stage2Card,
                              project: activeProject,
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        EmbeddedConceptCard(
                          concept: stage1Card,
                          project: activeProject,
                        ),
                        const SizedBox(height: 12),
                        EmbeddedConceptCard(
                          concept: stage2Card,
                          project: activeProject,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 22),
              ],

              // Search & Filter Bar
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search your projects or partners...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close),
                              )
                            : null,
                      ),
                    ),
                  ),
                  for (final item in const [
                    ('all', 'All'),
                    ('active', 'Active'),
                    ('completed', 'Completed'),
                  ])
                    ChoiceChip(
                      label: Text(item.$2),
                      selected: _statusFilter == item.$1,
                      onSelected: (_) =>
                          setState(() => _statusFilter = item.$1),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              if (state.projects.isEmpty)
                TspCard(
                  color: AppColors.warmPaper,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start Your First High School Service Project',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Define the local community need you want to address, pick a community partner, and track Asset Mapping & Design Thinking in one place.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => _createProjectDialog(context, state),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Create Your First Project'),
                      ),
                    ],
                  ),
                )
              else if (filtered.isEmpty)
                TspCard(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      const Text('No projects match the active search or status filter.'),
                      OutlinedButton.icon(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _statusFilter = 'all');
                        },
                        icon: const Icon(Icons.refresh, size: 17),
                        label: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                )
              else
                for (final project in filtered) ...[
                  _ProjectCard(
                    project: project,
                    loggedHours: state.totalHoursForProject(project.id),
                    isSelected: activeProject?.id == project.id,
                    onSelectActive: () => state.selectProject(project.id),
                    onTap: () {
                      state.selectProject(project.id);
                      context.go('/projects/${project.id}');
                    },
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.loggedHours,
    required this.isSelected,
    required this.onSelectActive,
    required this.onTap,
  });

  final ServiceProject project;
  final double loggedHours;
  final bool isSelected;
  final VoidCallback onSelectActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (project.milestoneProgress * 100).round();

    return TspCard(
      onTap: onTap,
      borderColor: isSelected ? AppColors.primary : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusPill(
                    status: project.status == 'active'
                        ? 'in_progress'
                        : 'completed',
                    labelOverride:
                        project.status == 'active' ? 'Active' : 'Completed',
                  ),
                  Text(project.serviceTrack, style: theme.textTheme.bodySmall),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(24),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'ACTIVE IN WORKSPACE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              if (!isSelected)
                TextButton(
                  onPressed: onSelectActive,
                  child: const Text('Set Active'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(project.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${project.partnerOrg} • ${loggedHours.toStringAsFixed(1)} / ${project.targetHours.toStringAsFixed(0)} hrs',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          Text(project.communityNeed, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(
            'Term: ${DateFormat.yMMMd().format(project.startDate)} – ${DateFormat.yMMMd().format(project.endDate)} • '
            'Stage ${project.currentStage}/4 • ${project.mappedAssets.length}/5 Assets • '
            '${project.savedConceptsCount}/4 Labs saved',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: project.milestoneProgress,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.secondary.withAlpha(28),
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${project.milestones.length} Milestones • $pct%',
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CreateProjectDialog extends StatefulWidget {
  const _CreateProjectDialog({
    required this.userId,
    required this.initialTrack,
  });

  final String userId;
  final String initialTrack;

  @override
  State<_CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<_CreateProjectDialog> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _needCtrl = TextEditingController();
  final TextEditingController _orgCtrl = TextEditingController();
  final TextEditingController _hoursCtrl = TextEditingController(text: '40');
  final TextEditingController _milestoneCtrl = TextEditingController();
  final TextEditingController _metricCtrl =
      TextEditingController(text: 'Sessions Hosted');
  late String _track;

  @override
  void initState() {
    super.initState();
    _track = widget.initialTrack;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _needCtrl.dispose();
    _orgCtrl.dispose();
    _hoursCtrl.dispose();
    _milestoneCtrl.dispose();
    _metricCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Service Project'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Project title',
                  hintText: 'e.g., Campus Food Pantry & Compost Drive',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _needCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Community need you are addressing',
                  hintText: 'What local barrier or gap are you tackling?',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _orgCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Site / Community partner',
                        hintText: 'e.g., Public Library',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: _hoursCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Target hrs',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey(_track),
                initialValue: _track,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Service track',
                ),
                items: [
                  for (final t in UserProfile.serviceTracks)
                    DropdownMenuItem(value: t, child: Text(t)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _track = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _milestoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'First milestone goal',
                  hintText: 'e.g., Host 8 neighborhood sessions',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _metricCtrl,
                decoration: const InputDecoration(
                  labelText: 'Milestone output label',
                ),
              ),
            ],
          ),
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
            final now = DateTime.now();
            final parsedHours = double.tryParse(_hoursCtrl.text.trim()) ?? 40;
            Navigator.of(context).pop(
              ServiceProject(
                id: 'proj-${now.millisecondsSinceEpoch}',
                userId: widget.userId,
                title: _titleCtrl.text.trim(),
                communityNeed: _needCtrl.text.trim().isEmpty
                    ? 'Student-led community service initiative.'
                    : _needCtrl.text.trim(),
                partnerOrg: _orgCtrl.text.trim().isEmpty
                    ? 'Independent Local Site'
                    : _orgCtrl.text.trim(),
                serviceTrack: _track,
                startDate: now,
                endDate: now.add(const Duration(days: 150)),
                targetHours: parsedHours > 0 ? parsedHours : 40,
                status: 'active',
                issueAreas: const ['Community Action', 'Youth Leadership'],
                milestones: [
                  if (_milestoneCtrl.text.trim().isNotEmpty)
                    ProjectMilestone(
                      id: 'ms-${now.millisecondsSinceEpoch}',
                      title: _milestoneCtrl.text.trim(),
                      metricLabel: _metricCtrl.text.trim().isEmpty
                          ? 'Outputs'
                          : _metricCtrl.text.trim(),
                      targetCount: 10,
                      currentCount: 0,
                    ),
                ],
                updatedAt: now,
              ),
            );
          },
          child: const Text('Save Project'),
        ),
      ],
    );
  }
}
