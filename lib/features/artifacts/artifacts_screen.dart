import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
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

  Future<void> _generate(AppState state, {required bool useAi}) async {
    await state.generateArtifact(_selectedType, useAi: useAi);
    if (!mounted) return;
    final notice = state.lastAiNotice;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          useAi
              ? (notice ??
                  'Generated editable draft from your project, Concept Cards & check-ins!')
              : 'Refreshed from your latest logged records.',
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
                  ? 'Common App Activity & Supplemental Narrative'
                  : 'Verified Civic Portfolio Summary',
          content: '',
          updatedAt: DateTime.now(),
        );
    final impactConcept = ConceptCardCatalog.byId('impact_reflection');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TspCard(
                color: AppColors.brandBlue.withAlpha(20),
                borderColor: AppColors.brandBlue.withAlpha(90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.brandBlue.withAlpha(42),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.description_outlined,
                            color: AppColors.primary,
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
                                'Synthesize your logged project scope, Concept Card responses, and Milestone Check-Ins into portable career and college materials.',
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
                          ('college_essay', 'College & Scholarship Essay'),
                          ('project_summary', 'Verified Civic Portfolio'),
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
                isGenerating: state.isGeneratingArtifact,
                onGenerateWithAi: () => _generate(state, useAi: true),
                onRefreshFromLogs: () => _generate(state, useAi: false),
                onOpenCopilotDrawer: () {
                  final prompt = _selectedType == 'resume_bullets'
                      ? 'Generate action-verb resume bullets from my logs'
                      : _selectedType == 'college_essay'
                          ? 'Draft Common App 150-char summary + essay'
                          : 'Build my Verified Civic Portfolio summary';
                  state.openCopilotWithPrompt(prompt);
                },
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
                            'Always review and verify generated bullets, hour totals, and essays before submitting.',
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
    required this.isGenerating,
    required this.onGenerateWithAi,
    required this.onRefreshFromLogs,
    required this.onOpenCopilotDrawer,
    required this.onSave,
  });

  final CareerArtifactDraft artifact;
  final bool isGenerating;
  final VoidCallback onGenerateWithAi;
  final VoidCallback onRefreshFromLogs;
  final VoidCallback onOpenCopilotDrawer;
  final void Function(String commonAppSummary, String content) onSave;

  @override
  State<_ArtifactEditorCard> createState() => _ArtifactEditorCardState();
}

class _ArtifactEditorCardState extends State<_ArtifactEditorCard> {
  late TextEditingController _commonAppCtrl;
  late TextEditingController _bodyCtrl;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEssay = widget.artifact.type == 'college_essay';
    final charCount = _commonAppCtrl.text.length;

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
                  Text(widget.artifact.title, style: theme.textTheme.titleLarge),
                  Text(
                    'Last updated ${DateFormat.yMMMd().add_jm().format(widget.artifact.updatedAt)}'
                    '${widget.artifact.isAiAssisted ? ' • AI-Assisted Draft' : ''}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed:
                        widget.isGenerating ? null : widget.onGenerateWithAi,
                    icon: const Icon(Icons.auto_awesome, size: 17),
                    label: Text(
                      widget.isGenerating
                          ? 'Generating...'
                          : widget.artifact.type == 'resume_bullets'
                              ? 'Generate Resume Bullets'
                              : widget.artifact.type == 'college_essay'
                                  ? 'Generate College Essay Draft'
                                  : 'Generate Civic Portfolio',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: widget.onOpenCopilotDrawer,
                    icon: const Icon(Icons.chat_bubble_outline, size: 17),
                    label: const Text('Coach in Drawer'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      final combined = isEssay && _commonAppCtrl.text.isNotEmpty
                          ? 'Common App (150 chars):\n${_commonAppCtrl.text}\n\nNarrative:\n${_bodyCtrl.text}'
                          : _bodyCtrl.text;
                      Clipboard.setData(ClipboardData(text: combined));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied artifact to clipboard!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: const Text('Copy'),
                  ),
                ],
              ),
            ],
          ),
          if (isEssay) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Common App Activity Description (150 chars max)',
                  style: theme.textTheme.labelLarge,
                ),
                const Spacer(),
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
                ? 'Supplemental / Personal Narrative Draft'
                : widget.artifact.type == 'resume_bullets'
                    ? 'Action-Verb Resume Bullets'
                    : 'Verified Portfolio Export Text',
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _bodyCtrl,
            maxLines: 11,
            decoration: const InputDecoration(
              alignLabelWithHint: true,
              hintText: 'Click Generate above to synthesize from your logs...',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: widget.onRefreshFromLogs,
                icon: const Icon(Icons.sync, size: 17),
                label: const Text('Refresh from My Logs'),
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
