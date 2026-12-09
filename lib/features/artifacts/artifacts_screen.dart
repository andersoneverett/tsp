import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/utils/web_print.dart';
import '../../core/widgets/concept_card_widget.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class ArtifactsScreen extends StatefulWidget {
  const ArtifactsScreen({super.key});

  @override
  State<ArtifactsScreen> createState() => _ArtifactsScreenState();
}

class _ArtifactsScreenState extends State<ArtifactsScreen> {
  String _selectedType = 'resume_bullets';

  void _buildFromLogs(AppState state, {required bool isRefresh}) {
    state.buildArtifact(_selectedType);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isRefresh
              ? 'Refreshed draft from your latest project, Concept Cards & check-ins.'
              : 'Built editable draft from your logged project, Concept Cards & check-ins!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final project = state.activeProject;
    final activeArtifact = state.artifactByType(
          _selectedType,
          projectId: project?.id,
        ) ??
        CareerArtifactDraft(
          id: 'art-${project?.id ?? 'default'}-$_selectedType',
          userId: state.currentUser.id,
          projectId: project?.id ?? '',
          type: _selectedType,
          title: _selectedType == 'resume_bullets'
              ? 'Service-to-Career Resume Bullets'
              : _selectedType == 'college_essay'
                  ? 'Common App Activity & Reflection Outline'
                  : 'Verified High School Service Summary',
          content: '',
          updatedAt: DateTime.now(),
        );
    final impactConcept = ConceptCardCatalog.byId('impact_reflection');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TspCard(
                color: const Color(0xFFEFF7FF),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.brandBlue.withAlpha(70),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.lightText,
                              width: 1.8,
                            ),
                          ),
                          child: const Icon(
                            Icons.description_outlined,
                            color: AppColors.lightText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Stage 3: Career & College Artifacts',
                                style: theme.textTheme.headlineSmall,
                              ),
                              Text(
                                'Translate your logged project scope, Concept Card responses, and Milestone Check-Ins into resume, Common App, and advisor-ready summaries.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tab in const [
                          ('resume_bullets', 'Resume Bullets'),
                          ('college_essay', 'Common App & Essay Outline'),
                          ('project_summary', 'Verified Service Summary'),
                        ])
                          ChoiceChip(
                            label: Text(tab.$2),
                            selected: _selectedType == tab.$1,
                            onSelected: (_) =>
                                setState(() => _selectedType = tab.$1),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (project != null && impactConcept != null) ...[
                EmbeddedConceptCard(
                  concept: impactConcept,
                  project: project,
                ),
                const SizedBox(height: 16),
              ],

              _ArtifactEditorCard(
                key: ValueKey(
                  '${activeArtifact.id}-${activeArtifact.updatedAt.millisecondsSinceEpoch}',
                ),
                artifact: activeArtifact,
                onBuildDraft: () => _buildFromLogs(state, isRefresh: false),
                onRefreshFromLogs: () => _buildFromLogs(state, isRefresh: true),
                onSave: (commonApp, body) {
                  state.saveArtifact(
                    activeArtifact.copyWith(
                      commonAppSummary: commonApp,
                      content: body,
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Artifact saved!')),
                  );
                },
              ),
              const SizedBox(height: 16),

              TspCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 18,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Always review, personalize, and verify hour totals and project details before submitting applications or advisor verification forms.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        TextButton(
                          onPressed: () =>
                              TspUrls.openExternal(TspUrls.privacy),
                          child: const Text('Privacy Policy'),
                        ),
                        TextButton(
                          onPressed: () => TspUrls.openExternal(TspUrls.terms),
                          child: const Text('Terms of Use'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArtifactEditorCard extends StatefulWidget {
  const _ArtifactEditorCard({
    super.key,
    required this.artifact,
    required this.onBuildDraft,
    required this.onRefreshFromLogs,
    required this.onSave,
  });

  final CareerArtifactDraft artifact;
  final VoidCallback onBuildDraft;
  final VoidCallback onRefreshFromLogs;
  final void Function(String commonAppSummary, String content) onSave;

  @override
  State<_ArtifactEditorCard> createState() => _ArtifactEditorCardState();
}

class _ArtifactEditorCardState extends State<_ArtifactEditorCard> {
  late TextEditingController _commonAppCtrl;
  late TextEditingController _bodyCtrl;
  bool _writeFromScratch = false;
  String? _copyConfirmation;

  @override
  void initState() {
    super.initState();
    _commonAppCtrl = TextEditingController(
      text: widget.artifact.commonAppSummary,
    );
    _bodyCtrl = TextEditingController(text: widget.artifact.content);
  }

  @override
  void dispose() {
    _commonAppCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _copyText(String text, String confirmationLabel) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() => _copyConfirmation = confirmationLabel);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(confirmationLabel)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEssay = widget.artifact.type == 'college_essay';
    final isSummary = widget.artifact.type == 'project_summary';
    final charCount = _commonAppCtrl.text.length;
    final hasContent = widget.artifact.content.trim().isNotEmpty ||
        widget.artifact.commonAppSummary.trim().isNotEmpty;

    if (!hasContent && !_writeFromScratch) {
      return TspCard(
        color: const Color(0xFFF7FBFF),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.civicGold,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.lightText, width: 1.5),
              ),
              child: const Text(
                'Editable Draft — Review & Personalize',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.lightText,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'No ${widget.artifact.typeLabel} Saved for This Project Yet',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Assemble an editable starting draft strictly from your logged project milestones, Concept Card notes, and Milestone Check-Ins.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: widget.onBuildDraft,
                  icon: const Icon(Icons.build_outlined, size: 17),
                  label: const Text('Build Draft from Logs'),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => _writeFromScratch = true),
                  child: const Text('Write from Scratch'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.civicGold.withAlpha(90),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.lightText,
                        width: 1.5,
                      ),
                    ),
                    child: const Text(
                      'Editable Draft — Review & Personalize',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.lightText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(widget.artifact.title, style: theme.textTheme.titleLarge),
                  Text(
                    'Last updated ${DateFormat.yMMMd().add_jm().format(widget.artifact.updatedAt)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: widget.onBuildDraft,
                    icon: const Icon(Icons.build_outlined, size: 17),
                    label: const Text('Build Draft from Logs'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      final combined = isEssay && _commonAppCtrl.text.isNotEmpty
                          ? 'Common App (150 chars):\n${_commonAppCtrl.text}\n\nReflection Outline:\n${_bodyCtrl.text}'
                          : _bodyCtrl.text;
                      final label = isEssay
                          ? 'Copied Common App & reflection outline to clipboard!'
                          : isSummary
                              ? 'Copied Verified Service Summary to clipboard!'
                              : 'Copied Resume Bullets to clipboard!';
                      _copyText(combined, label);
                    },
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: const Text('Copy'),
                  ),
                  if (isSummary)
                    OutlinedButton.icon(
                      onPressed: () {
                        final printed = triggerBrowserPrint();
                        if (!printed && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Print / Save PDF opens your browser print dialog in the web app.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.print_outlined, size: 17),
                      label: const Text('Print / Save PDF'),
                    ),
                ],
              ),
            ],
          ),
          if (_copyConfirmation != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFCCFBF1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.lightText, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 17,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _copyConfirmation!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lightText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isEssay) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Common App Activity Description (150 chars max)',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                Text(
                  '$charCount / 150',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: charCount > 150
                        ? AppColors.danger
                        : AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _copyText(
                    _commonAppCtrl.text,
                    'Copied Common App 150-char description!',
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 15),
                  label: const Text('Copy 150-char'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _commonAppCtrl,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText:
                    'Concise 150-character Common App Activities summary...',
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            isEssay
                ? '4-Part Reflection & Essay Outline'
                : widget.artifact.type == 'resume_bullets'
                    ? 'Action-Verb Resume Bullets'
                    : 'Verified Service Summary Export Text',
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _bodyCtrl,
            maxLines: 12,
            decoration: const InputDecoration(
              alignLabelWithHint: true,
              hintText:
                  'Click "Build Draft from Logs" above to assemble from your project & check-ins...',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: widget.onRefreshFromLogs,
                icon: const Icon(Icons.sync, size: 17),
                label: const Text('Refresh from Logs'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () =>
                    widget.onSave(_commonAppCtrl.text, _bodyCtrl.text),
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Save Draft'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
