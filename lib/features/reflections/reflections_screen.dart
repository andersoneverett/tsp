import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class ReflectionsScreen extends StatefulWidget {
  const ReflectionsScreen({super.key});

  @override
  State<ReflectionsScreen> createState() => _ReflectionsScreenState();
}

class _ReflectionsScreenState extends State<ReflectionsScreen> {
  int _activeStep = 0;

  static const List<String> _stepTitles = [
    'Service Objectives',
    'Action Commitments',
    'Engagement & Partners',
    'Snapshots of Success',
    'Future Pathways',
    'Sign-Off',
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final reflections = state.visibleReflections;
    final reflection = state.selectedReflection;
    final theme = Theme.of(context);

    if (reflection == null) {
      return const Center(child: Text('No monthly reflections found.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period Selector & Progress Header
              TspCard(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 700;
                    final selector = DropdownButtonFormField<String>(
                      key: ValueKey(reflection.id),
                      initialValue: reflection.id,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Reflection Month (MSR)',
                      ),
                      items: [
                        for (final r in reflections)
                          DropdownMenuItem(
                            value: r.id,
                            child: Text(
                              '${state.isSupervisorView ? "${r.memberName} • " : ""}${r.periodLabel} (${r.status.toUpperCase()})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (id) {
                        if (id != null) {
                          state.selectReflection(id);
                          setState(() => _activeStep = 0);
                        }
                      },
                    );

                    final headerInfo = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusPill(status: reflection.status),
                            const SizedBox(width: 10),
                            Text(
                              '${(reflection.completionRatio * 100).round()}% completed',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${reflection.periodLabel} Reflection — ${reflection.memberName}',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: reflection.completionRatio,
                            minHeight: 7,
                            backgroundColor:
                                theme.colorScheme.primary.withAlpha(24),
                          ),
                        ),
                      ],
                    );

                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          selector,
                          const SizedBox(height: 14),
                          headerInfo,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(flex: 6, child: headerInfo),
                        const SizedBox(width: 20),
                        Expanded(flex: 4, child: selector),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Step Editor Layout
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 840;
                  final editor = _ReflectionEditorBody(
                    key: ValueKey(reflection.id),
                    reflection: reflection,
                    activeStep: _activeStep,
                    stepCount: _stepTitles.length,
                    onStepChanged: (s) => setState(() => _activeStep = s),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 240,
                          child: TspCard(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              children: [
                                for (var i = 0; i < _stepTitles.length; i++)
                                  ListTile(
                                    dense: true,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    selected: _activeStep == i,
                                    selectedTileColor:
                                        theme.colorScheme.primary.withAlpha(24),
                                    leading: CircleAvatar(
                                      radius: 13,
                                      backgroundColor: _activeStep == i
                                          ? theme.colorScheme.primary
                                          : theme.dividerColor,
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: _activeStep == i
                                              ? theme.colorScheme.onPrimary
                                              : theme.textTheme.bodyMedium?.color,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      _stepTitles[i],
                                      style: TextStyle(
                                        fontWeight: _activeStep == i
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    onTap: () => setState(() => _activeStep = i),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(child: editor),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _stepTitles.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, i) {
                            return ChoiceChip(
                              label: Text('${i + 1}. ${_stepTitles[i]}'),
                              selected: _activeStep == i,
                              onSelected: (_) =>
                                  setState(() => _activeStep = i),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      editor,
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

class _ReflectionEditorBody extends StatefulWidget {
  const _ReflectionEditorBody({
    super.key,
    required this.reflection,
    required this.activeStep,
    required this.stepCount,
    required this.onStepChanged,
  });

  final MonthlyReflection reflection;
  final int activeStep;
  final int stepCount;
  final ValueChanged<int> onStepChanged;

  @override
  State<_ReflectionEditorBody> createState() => _ReflectionEditorBodyState();
}

class _ReflectionEditorBodyState extends State<_ReflectionEditorBody> {
  late TextEditingController _volunteerCtrl;
  late TextEditingController _partnershipsCtrl;
  late TextEditingController _snapshotsCtrl;
  late TextEditingController _targetInstCtrl;
  late TextEditingController _finalCommentsCtrl;
  late TextEditingController _supervisorFeedbackCtrl;

  @override
  void initState() {
    super.initState();
    final r = widget.reflection;
    _volunteerCtrl = TextEditingController(text: r.volunteerEngagement);
    _partnershipsCtrl =
        TextEditingController(text: r.partnershipsAndConnections);
    _snapshotsCtrl = TextEditingController(text: r.snapshotsOfSuccess);
    _targetInstCtrl = TextEditingController(
      text: r.pathways.targetInstitutionOrEmployer,
    );
    _finalCommentsCtrl = TextEditingController(text: r.finalComments);
    _supervisorFeedbackCtrl =
        TextEditingController(text: r.supervisorFeedback ?? '');
  }

  @override
  void dispose() {
    _volunteerCtrl.dispose();
    _partnershipsCtrl.dispose();
    _snapshotsCtrl.dispose();
    _targetInstCtrl.dispose();
    _finalCommentsCtrl.dispose();
    _supervisorFeedbackCtrl.dispose();
    super.dispose();
  }

  Future<void> _addCommitmentDialog(
    BuildContext context,
    AppState state,
    MonthlyReflection r,
  ) async {
    final titleCtrl = TextEditingController();
    final windowCtrl = TextEditingController(text: 'Next 2 weeks');
    var objectiveId = r.objectiveReflections.isNotEmpty
        ? r.objectiveReflections.first.objectiveId
        : 'general';

    final created = await showDialog<ActionCommitmentItem>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('New Action Commitment'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Specific commitment',
                        hintText: 'e.g., Host 2 youth info sessions at library',
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (r.objectiveReflections.isNotEmpty)
                      DropdownButtonFormField<String>(
                        initialValue: objectiveId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Linked Service Objective',
                        ),
                        items: [
                          for (final obj in r.objectiveReflections)
                            DropdownMenuItem(
                              value: obj.objectiveId,
                              child: Text(
                                obj.objectiveTitle,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) setDialogState(() => objectiveId = v);
                        },
                      ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: windowCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Target date / window',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    Navigator.of(dialogCtx).pop(
                      ActionCommitmentItem(
                        id: 'ac-${DateTime.now().millisecondsSinceEpoch}',
                        title: titleCtrl.text.trim(),
                        objectiveId: objectiveId,
                        status: 'in_progress',
                        targetWindow: windowCtrl.text.trim(),
                      ),
                    );
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    windowCtrl.dispose();

    if (created != null) {
      state.saveReflection(
        r.copyWith(actionCommitments: [...r.actionCommitments, created]),
      );
    }
  }

  Future<void> _simulateUploadDialog(
    BuildContext context,
    AppState state,
    MonthlyReflection r,
  ) async {
    final nameCtrl = TextEditingController(
      text: 'youth_service_highlight_${r.snapshotAttachments.length + 1}.jpg',
    );
    final fileName = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Attach Snapshot Media'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Uploads directly to Cloud Storage (or simulated Storage in Demo Mode).',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Photo or PDF filename',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogCtx).pop(nameCtrl.text.trim()),
            icon: const Icon(Icons.cloud_upload_outlined, size: 18),
            label: const Text('Upload'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();

    if (fileName != null && fileName.isNotEmpty) {
      final isPdf = fileName.toLowerCase().endsWith('.pdf');
      final bytes = Uint8List.fromList(utf8.encode('TSP snapshot media: $fileName'));
      await state.uploadSnapshotAttachment(
        r.id,
        fileName: fileName,
        bytes: bytes,
        contentType: isPdf ? 'application/pdf' : 'image/jpeg',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Attached $fileName to Snapshots of Success.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final r = widget.reflection;
    final theme = Theme.of(context);
    final isEditable = r.status == 'draft' && !state.isSupervisorView;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.activeStep == 0) _buildObjectivesStep(state, r, isEditable, theme),
        if (widget.activeStep == 1) _buildCommitmentsStep(context, state, r, isEditable, theme),
        if (widget.activeStep == 2) _buildEngagementStep(state, r, isEditable, theme),
        if (widget.activeStep == 3) _buildSnapshotsStep(context, state, r, isEditable, theme),
        if (widget.activeStep == 4) _buildPathwaysStep(state, r, isEditable, theme),
        if (widget.activeStep == 5) _buildSignOffStep(context, state, r, isEditable, theme),
        const SizedBox(height: 16),
        Row(
          children: [
            if (widget.activeStep > 0)
              OutlinedButton.icon(
                onPressed: () => widget.onStepChanged(widget.activeStep - 1),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Previous Step'),
              ),
            const Spacer(),
            if (widget.activeStep < widget.stepCount - 1)
              FilledButton.icon(
                onPressed: () => widget.onStepChanged(widget.activeStep + 1),
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Next Step'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildObjectivesStep(
    AppState state,
    MonthlyReflection r,
    bool isEditable,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TspCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Objectives & Outputs',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Log outputs achieved this month and capture brief reflections on momentum and support needs.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => state.openCopilotWithPrompt(
                  'Turn my rough notes into an MSR reflection draft',
                ),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: const Text('AI Draft Helper'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < r.objectiveReflections.length; i++) ...[
          _ObjectiveReflectionCard(
            entry: r.objectiveReflections[i],
            isEditable: isEditable,
            onChanged: (updated) {
              final next = [...r.objectiveReflections];
              next[i] = updated;
              state.saveReflection(r.copyWith(objectiveReflections: next));
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildCommitmentsStep(
    BuildContext context,
    AppState state,
    MonthlyReflection r,
    bool isEditable,
    ThemeData theme,
  ) {
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Action Commitments', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Track concrete commitments and flag blockers early so your supervisor can help.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isEditable)
                FilledButton.icon(
                  onPressed: () => _addCommitmentDialog(context, state, r),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Commitment'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (r.actionCommitments.isEmpty)
            const Text('No action commitments logged yet.')
          else
            for (var i = 0; i < r.actionCommitments.length; i++) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.actionCommitments[i].title,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        StatusPill(
                          status: r.actionCommitments[i].status,
                          labelOverride: r.actionCommitments[i].status ==
                                  'completed'
                              ? 'Completed'
                              : r.actionCommitments[i].status == 'blocked'
                                  ? 'Blocked'
                                  : 'In Progress',
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Target: ${r.actionCommitments[i].targetWindow}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (isEditable) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final st in const [
                            ('in_progress', 'In Progress'),
                            ('completed', 'Completed'),
                            ('blocked', 'Blocked'),
                          ])
                            ChoiceChip(
                              label: Text(st.$2),
                              selected: r.actionCommitments[i].status == st.$1,
                              onSelected: (_) {
                                final next = [...r.actionCommitments];
                                next[i] = next[i].copyWith(status: st.$1);
                                state.saveReflection(
                                  r.copyWith(actionCommitments: next),
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Widget _buildEngagementStep(
    AppState state,
    MonthlyReflection r,
    bool isEditable,
    ThemeData theme,
  ) {
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Volunteer Engagement & Partnerships',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Community members & youth volunteers mobilized this month',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              IconButton(
                onPressed: isEditable && r.communityMembersMobilized > 0
                    ? () => state.saveReflection(
                          r.copyWith(
                            communityMembersMobilized:
                                r.communityMembersMobilized - 1,
                          ),
                        )
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '${r.communityMembersMobilized}',
                style: theme.textTheme.titleLarge,
              ),
              IconButton(
                onPressed: isEditable
                    ? () => state.saveReflection(
                          r.copyWith(
                            communityMembersMobilized:
                                r.communityMembersMobilized + 1,
                          ),
                        )
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _volunteerCtrl,
            enabled: isEditable,
            maxLines: 3,
            onChanged: (v) =>
                state.saveReflection(r.copyWith(volunteerEngagement: v)),
            decoration: const InputDecoration(
              labelText: 'Volunteer & Community Event Highlights',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _partnershipsCtrl,
            enabled: isEditable,
            maxLines: 3,
            onChanged: (v) =>
                state.saveReflection(r.copyWith(partnershipsAndConnections: v)),
            decoration: const InputDecoration(
              labelText: 'Partnerships & Community Connections Built',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSnapshotsStep(
    BuildContext context,
    AppState state,
    MonthlyReflection r,
    bool isEditable,
    ThemeData theme,
  ) {
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Snapshots of Success', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Capture a qualitative win, quote, or proud moment from your service site.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => state.openCopilotWithPrompt(
                  'Draft a Snapshot of Success from my recent logs',
                ),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: const Text('Draft with AI'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _snapshotsCtrl,
            enabled: isEditable,
            maxLines: 5,
            onChanged: (v) =>
                state.saveReflection(r.copyWith(snapshotsOfSuccess: v)),
            decoration: const InputDecoration(
              labelText: 'Monthly Highlight Story',
              alignLabelWithHint: true,
              hintText:
                  'Share a moment where youth or community members led the way...',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Media Attachments', style: theme.textTheme.titleSmall),
              const Spacer(),
              if (isEditable)
                FilledButton.tonalIcon(
                  onPressed: () => _simulateUploadDialog(context, state, r),
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Attach Photo / PDF'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (r.snapshotAttachments.isEmpty)
            Text(
              'No media uploaded yet.',
              style: theme.textTheme.bodySmall,
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final att in r.snapshotAttachments)
                  Chip(
                    avatar: Icon(
                      att.contentType.contains('pdf')
                          ? Icons.picture_as_pdf_outlined
                          : Icons.image_outlined,
                      size: 16,
                    ),
                    label: Text(att.fileName),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPathwaysStep(
    AppState state,
    MonthlyReflection r,
    bool isEditable,
    ThemeData theme,
  ) {
    final p = r.pathways;
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Future Pathways Tracker', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Track post-service college, training, and career milestones alongside your service term.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Text('Post-Program Goal', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in const [
                ('employment', 'Employment'),
                ('education', 'Education'),
                ('both', 'Both'),
                ('exploring', 'Exploring'),
              ])
                ChoiceChip(
                  label: Text(option.$2),
                  selected: p.goal == option.$1,
                  onSelected: isEditable
                      ? (_) => state.saveReflection(
                            r.copyWith(
                              pathways: p.copyWith(goal: option.$1),
                            ),
                          )
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _targetInstCtrl,
            enabled: isEditable,
            onChanged: (v) => state.saveReflection(
              r.copyWith(
                pathways: p.copyWith(targetInstitutionOrEmployer: v),
              ),
            ),
            decoration: const InputDecoration(
              labelText: 'Target Institution / Training Program / Employer',
              prefixIcon: Icon(Icons.flag_outlined),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              _CounterChip(
                label: 'College / Program Apps',
                value: p.collegeAppsCount,
                enabled: isEditable,
                onChanged: (v) => state.saveReflection(
                  r.copyWith(pathways: p.copyWith(collegeAppsCount: v)),
                ),
              ),
              _CounterChip(
                label: 'Networking Events Attended',
                value: p.networkingEventsCount,
                enabled: isEditable,
                onChanged: (v) => state.saveReflection(
                  r.copyWith(pathways: p.copyWith(networkingEventsCount: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Milestone Checklist', style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('FAFSA Completed'),
            value: p.fafsaCompleted,
            onChanged: isEditable
                ? (v) => state.saveReflection(
                      r.copyWith(pathways: p.copyWith(fafsaCompleted: v)),
                    )
                : null,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Scholarship Applied'),
            value: p.scholarshipApplied,
            onChanged: isEditable
                ? (v) => state.saveReflection(
                      r.copyWith(pathways: p.copyWith(scholarshipApplied: v)),
                    )
                : null,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Accepted to Program / Job Offer'),
            value: p.accepted,
            onChanged: isEditable
                ? (v) => state.saveReflection(
                      r.copyWith(pathways: p.copyWith(accepted: v)),
                    )
                : null,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Financial Aid Documents Submitted'),
            value: p.financialAidDocsSubmitted,
            onChanged: isEditable
                ? (v) => state.saveReflection(
                      r.copyWith(
                        pathways: p.copyWith(financialAidDocsSubmitted: v),
                      ),
                    )
                : null,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Enrollment / Onboarding Registration Completed'),
            value: p.registrationCompleted,
            onChanged: isEditable
                ? (v) => state.saveReflection(
                      r.copyWith(
                        pathways: p.copyWith(registrationCompleted: v),
                      ),
                    )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSignOffStep(
    BuildContext context,
    AppState state,
    MonthlyReflection r,
    bool isEditable,
    ThemeData theme,
  ) {
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Final Comments & Supervisor Sign-Off',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _finalCommentsCtrl,
            enabled: isEditable,
            maxLines: 4,
            onChanged: (v) =>
                state.saveReflection(r.copyWith(finalComments: v)),
            decoration: const InputDecoration(
              labelText: 'Member Closing Reflection',
              alignLabelWithHint: true,
              hintText:
                  'Anything else you want your supervisor to know before next month?',
            ),
          ),
          if (r.submittedAt != null) ...[
            const SizedBox(height: 10),
            Text(
              'Submitted on ${DateFormat.yMMMd().add_jm().format(r.submittedAt!)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          if (isEditable)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Draft saved locally.')),
                    );
                  },
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text('Save Draft'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    state.submitReflection(r.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${r.periodLabel} Reflection submitted for supervisor sign-off!',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Submit Monthly Reflection'),
                ),
              ],
            ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Supervisor Review & Feedback',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (state.isSupervisorView)
                OutlinedButton.icon(
                  onPressed: () => state.openCopilotWithPrompt(
                    'Generate a 30-second Supervisor review brief for ${r.memberName}',
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 17),
                  label: const Text('30-Sec AI Brief'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _supervisorFeedbackCtrl,
            enabled: state.isSupervisorView && r.status != 'approved',
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Supervisor Feedback Thread',
              alignLabelWithHint: true,
              hintText: 'Share coaching encouragement or next-step guidance...',
            ),
          ),
          if (state.isSupervisorView && r.status == 'submitted') ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                state.approveReflection(
                  r.id,
                  feedback: _supervisorFeedbackCtrl.text,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Signed off on ${r.memberName}’s ${r.periodLabel} MSR!',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.verified_outlined, size: 18),
              label: const Text('Approve & Sign Off'),
            ),
          ],
          if (r.approvedAt != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.verified,
                  color: AppColors.success,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  'Approved on ${DateFormat.yMMMd().format(r.approvedAt!)}',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ObjectiveReflectionCard extends StatefulWidget {
  const _ObjectiveReflectionCard({
    required this.entry,
    required this.isEditable,
    required this.onChanged,
  });

  final ObjectiveReflectionEntry entry;
  final bool isEditable;
  final ValueChanged<ObjectiveReflectionEntry> onChanged;

  @override
  State<_ObjectiveReflectionCard> createState() =>
      _ObjectiveReflectionCardState();
}

class _ObjectiveReflectionCardState extends State<_ObjectiveReflectionCard> {
  late TextEditingController _activitiesCtrl;
  late TextEditingController _nextStepsCtrl;
  late TextEditingController _learningCtrl;

  @override
  void initState() {
    super.initState();
    _activitiesCtrl =
        TextEditingController(text: widget.entry.recentActivities);
    _nextStepsCtrl =
        TextEditingController(text: widget.entry.plannedNextSteps);
    _learningCtrl = TextEditingController(text: widget.entry.learningNeeds);
  }

  @override
  void dispose() {
    _activitiesCtrl.dispose();
    _nextStepsCtrl.dispose();
    _learningCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final theme = Theme.of(context);

    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(e.objectiveTitle, style: theme.textTheme.titleMedium),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(24),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Total: ${e.totalCumulative} / ${e.targetValue} ${e.metricLabel}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Achieved This Period (${e.metricLabel}):',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: widget.isEditable && e.achievedThisPeriod > 0
                    ? () => widget.onChanged(
                          e.copyWith(
                            achievedThisPeriod: e.achievedThisPeriod - 1,
                          ),
                        )
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '${e.achievedThisPeriod}',
                style: theme.textTheme.titleLarge,
              ),
              IconButton(
                onPressed: widget.isEditable
                    ? () => widget.onChanged(
                          e.copyWith(
                            achievedThisPeriod: e.achievedThisPeriod + 1,
                          ),
                        )
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
              const Spacer(),
              Text(
                'Prior: ${e.priorCumulative}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _activitiesCtrl,
            enabled: widget.isEditable,
            maxLines: 2,
            onChanged: (v) => widget.onChanged(e.copyWith(recentActivities: v)),
            decoration: const InputDecoration(
              labelText: 'Recent activities & how they moved the work forward',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nextStepsCtrl,
            enabled: widget.isEditable,
            maxLines: 2,
            onChanged: (v) => widget.onChanged(e.copyWith(plannedNextSteps: v)),
            decoration: const InputDecoration(
              labelText: 'Planned next steps',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _learningCtrl,
            enabled: widget.isEditable,
            maxLines: 2,
            onChanged: (v) => widget.onChanged(e.copyWith(learningNeeds: v)),
            decoration: const InputDecoration(
              labelText: 'Continuous learning opportunities needed',
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final int value;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          const SizedBox(width: 8),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: enabled && value > 0 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove, size: 18),
          ),
          Text('$value', style: theme.textTheme.titleMedium),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: enabled ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }
}
