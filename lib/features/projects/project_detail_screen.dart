import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/a11y_helpers.dart';
import '../../core/widgets/concept_card_widget.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({
    super.key,
    required this.projectId,
    this.initialTab = 0,
  });

  final String projectId;
  final int initialTab;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  late int _selectedTab;
  String _selectedBucketFilter = 'All';

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 3);
  }

  @override
  void didUpdateWidget(covariant ProjectDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab ||
        oldWidget.projectId != widget.projectId) {
      _selectedTab = widget.initialTab.clamp(0, 3);
    }
  }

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

  Future<void> _addAssetDialog(
    BuildContext context,
    AppState state,
    ServiceProject project,
  ) async {
    final asset = await showDialog<CommunityAsset>(
      context: context,
      builder: (_) => const _AddAssetDialog(),
    );

    if (asset != null) {
      state.addProjectAsset(project.id, asset);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added "${asset.name}" under ${asset.bucket}!'),
          ),
        );
      }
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
    final filteredAssets = _selectedBucketFilter == 'All'
        ? project.mappedAssets
        : project.mappedAssets
            .where((a) => a.bucket == _selectedBucketFilter)
            .toList();

    return Title(
      title: '${project.title} — TSP Workspace',
      color: AppColors.primary,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () => context.go('/projects'),
                  icon: const ExcludeSemantics(
                    child: Icon(Icons.arrow_back, size: 18),
                  ),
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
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
                              'Stage ${project.currentStage} of 4',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.lightText,
                              ),
                            ),
                          ),
                          Text(
                            project.serviceTrack,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TspHeading(
                        project.title,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${project.partnerOrg} • ${loggedHours.toStringAsFixed(1)} / ${project.targetHours.toStringAsFixed(0)} hrs logged • ${project.mappedAssets.length} / 5 Assets',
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
                            (0, 'Overview & Charter'),
                            (1, '5-Bucket Asset Map'),
                            (2, 'Milestones'),
                            (3, 'ABCD Curriculum Labs'),
                          ])
                            Semantics(
                              selected: _selectedTab == tab.$1,
                              label: '${tab.$2}, tab ${tab.$1 + 1} of 4',
                              child: ChoiceChip(
                                label: Text(tab.$2),
                                selected: _selectedTab == tab.$1,
                                onSelected: (_) =>
                                    setState(() => _selectedTab = tab.$1),
                              ),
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
                      TspHeading(
                        'Community Need',
                        style: theme.textTheme.titleMedium,
                      ),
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
                            label: 'High School Context',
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
                            label: const Text('Career & College Artifacts'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _CharterEditorCard(
                  key: ValueKey('charter-${project.id}-${project.updatedAt.millisecondsSinceEpoch}'),
                  project: project,
                  onSave: (updated) {
                    state.updateProject(updated);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Community Steward & Handoff Charter saved!'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _AdvisorEditorCard(
                  key: ValueKey('advisor-${project.id}-${project.updatedAt.millisecondsSinceEpoch}'),
                  project: project,
                  onSave: (updated) {
                    state.updateProject(updated);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Educator / Guidance Counselor info saved!'),
                      ),
                    );
                  },
                ),
              ],

              if (_selectedTab == 1) ...[
                TspCard(
                  color: const Color(0xFFF7FBFF),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TspHeading(
                                '5-Bucket Community Asset Map (Modules 4–5)',
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Document at least 5 strengths across Individuals, Associations, Institutions, Physical Spaces, and Local Economy.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: project.mappedAssets.length >= 5
                                  ? const Color(0xFFCCFBF1)
                                  : AppColors.civicGold,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.lightText,
                                width: 1.8,
                              ),
                            ),
                            child: Text(
                              '${project.mappedAssets.length} / 5 Assets Documented',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: AppColors.lightText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text('All (${project.mappedAssets.length})'),
                            selected: _selectedBucketFilter == 'All',
                            onSelected: (_) =>
                                setState(() => _selectedBucketFilter = 'All'),
                          ),
                          for (final bucket in CommunityAsset.buckets)
                            ChoiceChip(
                              label: Text(
                                '$bucket (${project.mappedAssets.where((a) => a.bucket == bucket).length})',
                              ),
                              selected: _selectedBucketFilter == bucket,
                              onSelected: (_) =>
                                  setState(() => _selectedBucketFilter = bucket),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () =>
                            _addAssetDialog(context, state, project),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Community Asset'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (filteredAssets.isEmpty)
                  TspCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No Assets Mapped in This View Yet',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Start by adding trusted adults, student clubs, libraries, or community rooms that can help sustain your work.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                else
                  for (final asset in filteredAssets) ...[
                    TspCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.brandBlue.withAlpha(55),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.lightText,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              asset.bucket,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.lightText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  asset.name,
                                  style: theme.textTheme.titleSmall,
                                ),
                                if (asset.strengthNote.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    asset.strengthNote,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove asset ${asset.name}',
                            onPressed: () {
                              state.removeProjectAsset(project.id, asset.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Removed "${asset.name}".'),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    textColor: AppColors.civicGold,
                                    onPressed: () =>
                                        state.addProjectAsset(project.id, asset),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.delete_outline, size: 19),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],

              if (_selectedTab == 2) ...[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    TspHeading(
                      'Project Milestones',
                      style: theme.textTheme.titleLarge,
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          _addMilestoneDialog(context, state, project),
                      icon: const ExcludeSemantics(
                        child: Icon(Icons.add, size: 18),
                      ),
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
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            Text(
                              m.title,
                              style: theme.textTheme.titleMedium,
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
                            backgroundColor: AppColors.lightText.withAlpha(45),
                            semanticsLabel: '${m.title} milestone progress',
                            semanticsValue:
                                '${(m.progress * 100).round()}%',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],

              if (_selectedTab == 3) ...[
                for (var i = 0; i < ConceptCardCatalog.all.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  EmbeddedConceptCard(
                    concept: ConceptCardCatalog.all[i],
                    project: project,
                    initiallyExpanded: i == project.currentStage - 1,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _CharterEditorCard extends StatefulWidget {
  const _CharterEditorCard({
    super.key,
    required this.project,
    required this.onSave,
  });

  final ServiceProject project;
  final void Function(ServiceProject updated) onSave;

  @override
  State<_CharterEditorCard> createState() => _CharterEditorCardState();
}

class _CharterEditorCardState extends State<_CharterEditorCard> {
  late TextEditingController _nameCtrl;
  late TextEditingController _roleCtrl;
  late TextEditingController _orgCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _planCtrl;
  late bool _handoffCompleted;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.project.stewardName);
    _roleCtrl = TextEditingController(text: widget.project.stewardRole);
    _orgCtrl = TextEditingController(
      text: widget.project.stewardOrg.isNotEmpty
          ? widget.project.stewardOrg
          : widget.project.partnerOrg,
    );
    _emailCtrl = TextEditingController(text: widget.project.stewardEmail);
    _planCtrl = TextEditingController(text: widget.project.handoffPlan);
    _handoffCompleted = widget.project.handoffCompleted;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _orgCtrl.dispose();
    _emailCtrl.dispose();
    _planCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TspCard(
      color: const Color(0xFFFFFBEB),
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
                'Community Steward & Sustainability Charter (Stage 3–4)',
                style: theme.textTheme.titleMedium,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _handoffCompleted
                      ? const Color(0xFFCCFBF1)
                      : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.lightText, width: 1.5),
                ),
                child: Text(
                  _handoffCompleted ? 'Handoff Complete' : 'Continuity Charter',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.lightText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Name the local partner steward and describe how materials, roles, or guides will remain active after your service term.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TspResponsivePair(
            first: TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Community steward name',
                hintText: 'e.g., Ms. Rosa Ortiz',
              ),
            ),
            second: TextField(
              controller: _roleCtrl,
              decoration: const InputDecoration(
                labelText: 'Steward role / title',
                hintText: 'e.g., Youth Services Librarian',
              ),
            ),
          ),
          const SizedBox(height: 12),
          TspResponsivePair(
            first: TextField(
              controller: _orgCtrl,
              decoration: const InputDecoration(
                labelText: 'Partner organization',
              ),
            ),
            second: TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Steward email',
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _planCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Sustainability & handoff plan',
              hintText:
                  'What reusable playbook, club officers, or partner workflows keep this going next year?',
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sustainability handoff completed with steward'),
            value: _handoffCompleted,
            onChanged: (v) => setState(() => _handoffCompleted = v),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () {
                widget.onSave(
                  widget.project.copyWith(
                    stewardName: _nameCtrl.text.trim(),
                    stewardRole: _roleCtrl.text.trim(),
                    stewardOrg: _orgCtrl.text.trim(),
                    stewardEmail: _emailCtrl.text.trim(),
                    handoffPlan: _planCtrl.text.trim(),
                    handoffCompleted: _handoffCompleted,
                  ),
                );
              },
              icon: const Icon(Icons.save_outlined, size: 17),
              label: const Text('Save Charter'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvisorEditorCard extends StatefulWidget {
  const _AdvisorEditorCard({
    super.key,
    required this.project,
    required this.onSave,
  });

  final ServiceProject project;
  final void Function(ServiceProject updated) onSave;

  @override
  State<_AdvisorEditorCard> createState() => _AdvisorEditorCardState();
}

class _AdvisorEditorCardState extends State<_AdvisorEditorCard> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late String _role;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.project.advisorName);
    _emailCtrl = TextEditingController(text: widget.project.advisorEmail);
    _role = ServiceProject.advisorRoles.contains(widget.project.advisorRole)
        ? widget.project.advisorRole
        : ServiceProject.advisorRoles.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TspHeading(
            'Educator / Guidance Counselor',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Include your school counselor or club advisor so they appear cleanly on your Verified Service Summary sign-off block.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TspResponsivePair(
            first: TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Advisor / counselor name',
                hintText: 'e.g., Ms. Elena Vance',
              ),
            ),
            second: DropdownButtonFormField<String>(
              key: ValueKey(_role),
              initialValue: _role,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'School role'),
              items: [
                for (final r in ServiceProject.advisorRoles)
                  DropdownMenuItem(value: r, child: Text(r)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _role = v);
              },
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Advisor / counselor email',
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                widget.onSave(
                  widget.project.copyWith(
                    advisorName: _nameCtrl.text.trim(),
                    advisorRole: _role,
                    advisorEmail: _emailCtrl.text.trim(),
                  ),
                );
              },
              icon: const Icon(Icons.save_outlined, size: 17),
              label: const Text('Save Advisor'),
            ),
          ),
        ],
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
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 160, maxWidth: 260),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(value, style: theme.textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}

class _AddAssetDialog extends StatefulWidget {
  const _AddAssetDialog();

  @override
  State<_AddAssetDialog> createState() => _AddAssetDialogState();
}

class _AddAssetDialogState extends State<_AddAssetDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  String _bucket = CommunityAsset.buckets.first;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      CommunityAsset(
        id: 'asset-${DateTime.now().millisecondsSinceEpoch}',
        name: _nameCtrl.text.trim(),
        bucket: _bucket,
        strengthNote: _noteCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Community Asset'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey(_bucket),
                  initialValue: _bucket,
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'ABCD Asset Bucket'),
                  items: [
                    for (final b in CommunityAsset.buckets)
                      DropdownMenuItem(value: b, child: Text(b)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _bucket = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  autofocus: true,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter an asset or resource name'
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Asset / resource name',
                    hintText: 'e.g., School Library Study Room or Robotics Club',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'How this strength supports the project',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save Asset'),
        ),
      ],
    );
  }
}

class _AddMilestoneDialog extends StatefulWidget {
  const _AddMilestoneDialog();

  @override
  State<_AddMilestoneDialog> createState() => _AddMilestoneDialogState();
}

class _AddMilestoneDialogState extends State<_AddMilestoneDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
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

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      ProjectMilestone(
        id: 'ms-${DateTime.now().millisecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        metricLabel:
            _metricCtrl.text.trim().isEmpty ? 'Outputs' : _metricCtrl.text.trim(),
        targetCount: int.tryParse(_targetCtrl.text.trim()) ?? 10,
        currentCount: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Project Milestone'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  autofocus: true,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter a milestone title'
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Milestone title',
                    hintText: 'e.g., Run 5 neighborhood workshops',
                  ),
                ),
                const SizedBox(height: 12),
                TspResponsivePair(
                  breakpoint: 360,
                  firstFlex: 2,
                  secondFlex: 1,
                  first: TextFormField(
                    controller: _metricCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Metric label',
                    ),
                  ),
                  second: TextFormField(
                    controller: _targetCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter > 0';
                      return null;
                    },
                    decoration: const InputDecoration(labelText: 'Goal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
