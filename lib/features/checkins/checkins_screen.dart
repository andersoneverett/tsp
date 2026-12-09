import 'dart:convert';
import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/concept_card_widget.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class CheckInsScreen extends StatelessWidget {
  const CheckInsScreen({super.key});

  Future<void> _logCheckInDialog(
    BuildContext context,
    AppState state,
    ServiceProject project,
  ) async {
    final created = await showDialog<MilestoneCheckIn>(
      context: context,
      builder: (_) => _LogCheckInDialog(
        userId: state.currentUser.id,
        project: project,
        onUploadMedia: (fileName, bytes, contentType) => state.uploadCheckInMedia(
          fileName: fileName,
          bytes: bytes,
          contentType: contentType,
        ),
      ),
    );

    if (created != null) {
      state.logMilestoneCheckIn(created);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Logged "${created.title}" (${created.hoursLogged.toStringAsFixed(1)}h)!',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final project = state.activeProject;
    final theme = Theme.of(context);

    if (project == null) {
      return Center(
        child: TspCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Create a Service Project first to log check-ins.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/projects'),
                child: const Text('Go to Scope & Ideate'),
              ),
            ],
          ),
        ),
      );
    }

    final checkIns = state.checkInsForProject(project.id);
    final totalHours = state.totalHoursForProject(project.id);
    final progress = project.targetHours > 0
        ? (totalHours / project.targetHours).clamp(0.0, 1.0)
        : 0.0;
    final listeningConcept =
        ConceptCardCatalog.byId('stakeholder_listening');
    final impactConcept = ConceptCardCatalog.byId('impact_reflection');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stage 2 Summary Card
              TspCard(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 700;
                    final selector = DropdownButtonFormField<String>(
                      key: ValueKey(project.id),
                      initialValue: project.id,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Active Service Project',
                      ),
                      items: [
                        for (final p in state.projects)
                          DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              p.title,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (id) {
                        if (id != null) state.selectProject(id);
                      },
                    );

                    final info = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stage 2: Log & Reflect (Milestone Check-Ins)',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${totalHours.toStringAsFixed(1)} of ${project.targetHours.toStringAsFixed(0)} hrs logged across ${checkIns.length} check-ins • ${project.partnerOrg}',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final cat in MilestoneCheckIn.categories)
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  '$cat: ${state.hoursByCategory(project.id, cat).toStringAsFixed(1)}h',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );

                    final ring = ProgressRing(
                      progress: progress,
                      size: 74,
                      color: AppColors.primary,
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isNarrow) ...[
                          selector,
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: info),
                              const SizedBox(width: 12),
                              ring,
                            ],
                          ),
                        ] else
                          Row(
                            children: [
                              Expanded(flex: 6, child: info),
                              const SizedBox(width: 16),
                              Expanded(flex: 4, child: selector),
                              const SizedBox(width: 18),
                              ring,
                            ],
                          ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: () =>
                                  _logCheckInDialog(context, state, project),
                              icon: const Icon(Icons.add_task, size: 18),
                              label: const Text('Log Milestone Check-In'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go('/artifacts'),
                              icon: const Icon(
                                Icons.description_outlined,
                                size: 18,
                              ),
                              label: const Text('Translate to Career Artifacts'),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Embedded Stakeholder Listening & Impact Reflection Concept Cards
              if (listeningConcept != null || impactConcept != null) ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 820;
                    if (isWide &&
                        listeningConcept != null &&
                        impactConcept != null) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: EmbeddedConceptCard(
                              concept: listeningConcept,
                              project: project,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: EmbeddedConceptCard(
                              concept: impactConcept,
                              project: project,
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        if (listeningConcept != null)
                          EmbeddedConceptCard(
                            concept: listeningConcept,
                            project: project,
                          ),
                        if (listeningConcept != null && impactConcept != null)
                          const SizedBox(height: 12),
                        if (impactConcept != null)
                          EmbeddedConceptCard(
                            concept: impactConcept,
                            project: project,
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],

              Text(
                'Check-In Timeline (${checkIns.length})',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),

              if (checkIns.isEmpty)
                const TspCard(
                  child: Text(
                    'No Milestone Check-Ins yet. Tap "Log Milestone Check-In" above to record your first session!',
                  ),
                )
              else
                for (final item in checkIns) ...[
                  _CheckInCard(
                    item: item,
                    onDelete: () => state.deleteCheckIn(item.id),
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

class _CheckInCard extends StatelessWidget {
  const _CheckInCard({required this.item, required this.onDelete});

  final MilestoneCheckIn item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brandBlue.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${DateFormat.yMMMd().format(item.date)} • ${item.hoursLogged.toStringAsFixed(1)}h',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                visualDensity: VisualDensity.compact,
                label: Text(
                  item.category,
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Delete check-in',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(item.title, style: theme.textTheme.titleLarge),
          if (item.stakeholderInsight.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Stakeholder Listening Insight',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 2),
            Text(item.stakeholderInsight, style: theme.textTheme.bodyMedium),
          ],
          if (item.impactReflection.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Impact Reflection', style: theme.textTheme.labelLarge),
            const SizedBox(height: 2),
            Text(item.impactReflection, style: theme.textTheme.bodyMedium),
          ],
          if (item.nextStep.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Next step: ${item.nextStep}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (item.attachments.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final att in item.attachments)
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
        ],
      ),
    );
  }
}

class _LogCheckInDialog extends StatefulWidget {
  const _LogCheckInDialog({
    required this.userId,
    required this.project,
    required this.onUploadMedia,
  });

  final String userId;
  final ServiceProject project;
  final Future<CheckInAttachment> Function(
    String fileName,
    Uint8List bytes,
    String contentType,
  ) onUploadMedia;

  @override
  State<_LogCheckInDialog> createState() => _LogCheckInDialogState();
}

class _LogCheckInDialogState extends State<_LogCheckInDialog> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _hoursCtrl = TextEditingController(text: '3.0');
  final TextEditingController _listeningCtrl = TextEditingController();
  final TextEditingController _reflectionCtrl = TextEditingController();
  final TextEditingController _nextStepCtrl = TextEditingController();
  late String _category;
  String? _milestoneId;
  int _milestoneDelta = 1;
  final List<CheckInAttachment> _attachments = [];

  @override
  void initState() {
    super.initState();
    _category = MilestoneCheckIn.categories.first;
    _milestoneId = widget.project.milestones.isNotEmpty
        ? widget.project.milestones.first.id
        : null;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _hoursCtrl.dispose();
    _listeningCtrl.dispose();
    _reflectionCtrl.dispose();
    _nextStepCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log Milestone Check-In'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Session or milestone title',
                  hintText: 'e.g., Hosted Thursday Peer Tech Clinic',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: _hoursCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Hours'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey(_category),
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Activity type',
                      ),
                      items: [
                        for (final cat in MilestoneCheckIn.categories)
                          DropdownMenuItem(value: cat, child: Text(cat)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                ],
              ),
              if (widget.project.milestones.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(_milestoneId),
                        initialValue: _milestoneId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Linked milestone',
                        ),
                        items: [
                          for (final m in widget.project.milestones)
                            DropdownMenuItem(
                              value: m.id,
                              child: Text(
                                m.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _milestoneId = v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 100,
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(_milestoneDelta),
                        initialValue: _milestoneDelta,
                        decoration: const InputDecoration(
                          labelText: 'Progress',
                        ),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('+0')),
                          DropdownMenuItem(value: 1, child: Text('+1')),
                          DropdownMenuItem(value: 2, child: Text('+2')),
                          DropdownMenuItem(value: 5, child: Text('+5')),
                          DropdownMenuItem(value: 10, child: Text('+10')),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _milestoneDelta = v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _listeningCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Stakeholder Listening insight',
                  hintText: 'What did peers, neighbors, or partners share?',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reflectionCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Impact Reflection (outcomes & skills)',
                  hintText: 'What changed or what skill did you strengthen?',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nextStepCtrl,
                decoration: const InputDecoration(
                  labelText: 'Next concrete step',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final fileName =
                          'checkin_artifact_${_attachments.length + 1}.jpg';
                      final att = await widget.onUploadMedia(
                        fileName,
                        Uint8List.fromList(utf8.encode('TSP snapshot $fileName')),
                        'image/jpeg',
                      );
                      if (!mounted) return;
                      setState(() => _attachments.add(att));
                    },
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 17,
                    ),
                    label: const Text('Attach Photo / PDF'),
                  ),
                  for (final att in _attachments)
                    Chip(label: Text(att.fileName)),
                ],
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
            final hrs =
                (double.tryParse(_hoursCtrl.text.trim()) ?? 1.0).clamp(0.25, 24.0);
            Navigator.of(context).pop(
              MilestoneCheckIn(
                id: 'ci-${now.millisecondsSinceEpoch}',
                userId: widget.userId,
                projectId: widget.project.id,
                date: now,
                title: _titleCtrl.text.trim(),
                hoursLogged: hrs,
                category: _category,
                milestoneId: _milestoneId,
                milestoneDelta: _milestoneDelta,
                stakeholderInsight: _listeningCtrl.text.trim(),
                impactReflection: _reflectionCtrl.text.trim(),
                nextStep: _nextStepCtrl.text.trim(),
                attachments: _attachments,
                createdAt: now,
              ),
            );
          },
          child: const Text('Save Check-In'),
        ),
      ],
    );
  }
}
