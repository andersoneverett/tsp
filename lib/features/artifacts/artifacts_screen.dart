import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/utils/web_print.dart';
import '../../core/widgets/a11y_helpers.dart';
import '../../core/widgets/concept_card_widget.dart';
import '../../core/widgets/status_pill.dart';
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
                  : _selectedType == 'steward_handoff'
                      ? 'Community Steward Handoff Brief'
                      : 'Verified High School Service Summary',
          content: '',
          updatedAt: DateTime.now(),
        );
    final stage4Concept = ConceptCardCatalog.byId(ConceptCardCatalog.stage4Sustain);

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
                              TspHeading(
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
                        for (final entry in const [
                          ('resume_bullets', 'Resume Bullets'),
                          ('college_essay', 'Common App & Essay'),
                          ('project_summary', 'Verification Packet'),
                          ('steward_handoff', 'Steward Handoff'),
                        ].indexed)
                          Semantics(
                            selected: _selectedType == entry.$2.$1,
                            label: '${entry.$2.$2}, tab ${entry.$1 + 1} of 4',
                            child: ChoiceChip(
                              label: Text(entry.$2.$2),
                              selected: _selectedType == entry.$2.$1,
                              onSelected: (_) =>
                                  setState(() => _selectedType = entry.$2.$1),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (project != null && stage4Concept != null) ...[
                EmbeddedConceptCard(
                  concept: stage4Concept,
                  project: project,
                ),
                const SizedBox(height: 16),
              ],

              if (_selectedType == 'project_summary' && project != null) ...[
                _AdultVerificationCard(
                  project: project,
                  currentLoggedHours: state.totalHoursForProject(project.id),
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
                        Semantics(
                          link: true,
                          hint: 'Opens in new window',
                          child: TextButton(
                            onPressed: () =>
                                TspUrls.openExternal(TspUrls.privacy),
                            child: const Text('Privacy Policy'),
                          ),
                        ),
                        Semantics(
                          link: true,
                          hint: 'Opens in new window',
                          child: TextButton(
                            onPressed: () => TspUrls.openExternal(TspUrls.terms),
                            child: const Text('Terms of Use'),
                          ),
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
    final isHandoff = widget.artifact.type == 'steward_handoff';
    final canPrint = isSummary || isHandoff;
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
                          : isHandoff
                              ? 'Copied Steward Handoff Brief to clipboard!'
                              : isSummary
                                  ? 'Copied Verification Packet to clipboard!'
                                  : 'Copied Resume Bullets to clipboard!';
                      _copyText(combined, label);
                    },
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: const Text('Copy'),
                  ),
                  if (canPrint)
                    OutlinedButton.icon(
                      onPressed: () {
                        final printed = triggerBrowserPrint(
                          title: widget.artifact.title,
                          textContent: _bodyCtrl.text,
                        );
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
                      icon: const ExcludeSemantics(
                        child: Icon(Icons.print_outlined, size: 17),
                      ),
                      label: const Text('Print / Save PDF'),
                    ),
                ],
              ),
            ],
          ),
          if (_copyConfirmation != null) ...[
            const SizedBox(height: 12),
            Semantics(
              container: true,
              liveRegion: true,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFCCFBF1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.lightText, width: 1.5),
                ),
                child: Row(
                  children: [
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.check_circle_outline,
                        size: 17,
                        color: AppColors.secondary,
                      ),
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
            ),
          ],
          if (isEssay) ...[
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                ExcludeSemantics(
                  child: Text(
                    'Common App Activity Description (150 chars max)',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (charCount > 150) ...[
                            const Icon(
                              Icons.error_outline,
                              size: 15,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            charCount > 150
                                ? '$charCount / 150 (${charCount - 150} over limit)'
                                : '$charCount / 150',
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
                    ),
                    TextButton.icon(
                      onPressed: () => _copyText(
                        _commonAppCtrl.text,
                        'Copied Common App 150-char description!',
                      ),
                      icon: const ExcludeSemantics(
                        child: Icon(Icons.copy_rounded, size: 15),
                      ),
                      label: const Text('Copy 150-char'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Semantics(
              label: 'Common App Activity Description (150 chars max)',
              textField: true,
              child: TextField(
                controller: _commonAppCtrl,
                maxLines: 2,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText:
                      'Concise 150-character Common App Activities summary...',
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ExcludeSemantics(
            child: Text(
              isEssay
                  ? '4-Part Reflection & Essay Outline'
                  : widget.artifact.type == 'resume_bullets'
                      ? 'Action-Verb Resume Bullets'
                      : isHandoff
                          ? 'Community Steward Handoff Brief Export Text'
                          : 'Verified Service Summary Export Text',
              style: theme.textTheme.labelLarge,
            ),
          ),
          const SizedBox(height: 6),
          Semantics(
            label: isEssay
                ? '4-Part Reflection & Essay Outline'
                : widget.artifact.type == 'resume_bullets'
                    ? 'Action-Verb Resume Bullets'
                    : isHandoff
                        ? 'Community Steward Handoff Brief Export Text'
                        : 'Verified Service Summary Export Text',
            textField: true,
            child: TextField(
              controller: _bodyCtrl,
              maxLines: 12,
              decoration: const InputDecoration(
                alignLabelWithHint: true,
                hintText:
                    'Click "Build Draft from Logs" above to assemble from your project & check-ins...',
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: widget.onRefreshFromLogs,
                icon: const ExcludeSemantics(
                  child: Icon(Icons.sync, size: 17),
                ),
                label: const Text('Refresh from Logs'),
              ),
              FilledButton.icon(
                onPressed: () =>
                    widget.onSave(_commonAppCtrl.text, _bodyCtrl.text),
                icon: const ExcludeSemantics(
                  child: Icon(Icons.save_outlined, size: 18),
                ),
                label: const Text('Save Draft'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdultVerificationCard extends StatefulWidget {
  const _AdultVerificationCard({
    required this.project,
    required this.currentLoggedHours,
  });

  final ServiceProject project;
  final double currentLoggedHours;

  @override
  State<_AdultVerificationCard> createState() => _AdultVerificationCardState();
}

class _AdultVerificationCardState extends State<_AdultVerificationCard> {
  String? _bannerMessage;

  Future<void> _openRequestDialog(
    BuildContext context,
    AppState state,
    String roleType,
  ) async {
    final created = await showDialog<VerificationRequest>(
      context: context,
      builder: (_) => _RequestVerificationDialog(
        state: state,
        project: widget.project,
        roleType: roleType,
      ),
    );
    if (created != null && mounted) {
      setState(() {
        _bannerMessage =
            'Verification link generated for ${created.verifierName}. Copy the link & message below or open an email draft.';
      });
    }
  }

  Future<void> _copyShareMessage(VerificationRequest req) async {
    await Clipboard.setData(ClipboardData(text: req.buildShareMessage()));
    if (!mounted) return;
    setState(() {
      _bannerMessage =
          'Copied verification message and magic link (${req.verifyUrl}) to clipboard!';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied verification link & message to clipboard!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final stewardReq = state.latestVerificationForRole(
      widget.project.id,
      VerificationRequest.roleSteward,
    );
    final advisorReq = state.latestVerificationForRole(
      widget.project.id,
      VerificationRequest.roleAdvisor,
    );

    return TspCard(
      color: const Color(0xFFFFFBEB),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.lightText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: TspHeading(
                      'Adult Verification & Sign-Off',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const StatusPill(
                status: 'active',
                labelOverride: 'Zero-Account Magic Links',
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Send a single-use verification link to your Community Steward or School Advisor. Adults review your frozen hours snapshot and sign off in seconds without creating a TSP account.',
            style: theme.textTheme.bodySmall,
          ),
          if (_bannerMessage != null) ...[
            const SizedBox(height: 12),
            Semantics(
              container: true,
              liveRegion: true,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFCCFBF1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.lightText, width: 1.5),
                ),
                child: Text(
                  _bannerMessage!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightText,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          _VerificationRoleRow(
            title: 'Community Steward',
            roleType: VerificationRequest.roleSteward,
            request: stewardReq,
            currentLoggedHours: widget.currentLoggedHours,
            isDemoMode: state.isDemoMode,
            onRequest: () => _openRequestDialog(
              context,
              state,
              VerificationRequest.roleSteward,
            ),
            onCopyLink: stewardReq != null
                ? () => _copyShareMessage(stewardReq)
                : null,
            onEmailDraft: stewardReq != null
                ? () => TspUrls.openExternal(stewardReq.buildMailtoUrl())
                : null,
            onOpenVerifyPage: stewardReq != null
                ? () => context.push('/verify/${stewardReq.id}')
                : null,
          ),
          const SizedBox(height: 12),
          _VerificationRoleRow(
            title: 'Guidance Counselor / Advisor',
            roleType: VerificationRequest.roleAdvisor,
            request: advisorReq,
            currentLoggedHours: widget.currentLoggedHours,
            isDemoMode: state.isDemoMode,
            onRequest: () => _openRequestDialog(
              context,
              state,
              VerificationRequest.roleAdvisor,
            ),
            onCopyLink: advisorReq != null
                ? () => _copyShareMessage(advisorReq)
                : null,
            onEmailDraft: advisorReq != null
                ? () => TspUrls.openExternal(advisorReq.buildMailtoUrl())
                : null,
            onOpenVerifyPage: advisorReq != null
                ? () => context.push('/verify/${advisorReq.id}')
                : null,
          ),
        ],
      ),
    );
  }
}

class _VerificationRoleRow extends StatelessWidget {
  const _VerificationRoleRow({
    required this.title,
    required this.roleType,
    required this.request,
    required this.currentLoggedHours,
    required this.isDemoMode,
    required this.onRequest,
    required this.onCopyLink,
    required this.onEmailDraft,
    required this.onOpenVerifyPage,
  });

  final String title;
  final String roleType;
  final VerificationRequest? request;
  final double currentLoggedHours;
  final bool isDemoMode;
  final VoidCallback onRequest;
  final VoidCallback? onCopyLink;
  final VoidCallback? onEmailDraft;
  final VoidCallback? onOpenVerifyPage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final req = request;
    final modified =
        req != null && req.isModifiedSinceVerification(currentLoggedHours);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightText, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              if (req == null)
                const StatusPill(
                  status: 'not_started',
                  labelOverride: 'Not Requested',
                )
              else if (req.isPending)
                const StatusPill(
                  status: 'pending',
                  labelOverride: 'Pending Sign-Off',
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    const StatusPill(
                      status: 'completed',
                      labelOverride: 'Verified',
                    ),
                    if (modified)
                      const StatusPill(
                        status: 'blocked',
                        labelOverride: 'Modified Since Verification',
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (req == null) ...[
            Text(
              roleType == VerificationRequest.roleSteward
                  ? 'Request a verified sign-off from your Community Steward when hours or milestones are ready to review.'
                  : 'Request an official counselor or advisor sign-off for graduation credits or college applications.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: onRequest,
              icon: const Icon(Icons.send_outlined, size: 16),
              label: const Text('Request Verification'),
            ),
          ] else if (req.isPending) ...[
            Text(
              'Awaiting sign-off from ${req.verifierName}'
              '${req.verifierOrg.isNotEmpty ? ' (${req.verifierOrg})' : ''} • Snapshot: ${req.snapshotTotalHours.toStringAsFixed(1)} hrs',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.lightText,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onCopyLink,
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy Link & Message'),
                ),
                Semantics(
                  link: true,
                  hint: 'Opens email application',
                  child: OutlinedButton.icon(
                    onPressed: onEmailDraft,
                    icon: const ExcludeSemantics(
                      child: Icon(Icons.email_outlined, size: 16),
                    ),
                    label: const Text('Open Email Draft'),
                  ),
                ),
                if (isDemoMode)
                  OutlinedButton.icon(
                    onPressed: onOpenVerifyPage,
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Preview Verification Page'),
                  ),
              ],
            ),
          ] else ...[
            Text(
              'Verified by ${req.signedName}'
              '${req.verifierTitle.isNotEmpty ? ', ${req.verifierTitle}' : ''}'
              '${req.verifierOrg.isNotEmpty ? ' (${req.verifierOrg})' : ''}'
              ' on ${DateFormat.yMMMd().format(req.verifiedAt ?? req.createdAt)} • ID: ${req.shortId}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.lightText,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (modified) ...[
              const SizedBox(height: 6),
              Text(
                'You logged ${currentLoggedHours.toStringAsFixed(1)} hrs total since this ${req.snapshotTotalHours.toStringAsFixed(1)} hr snapshot was signed. Send an updated verification link to include new hours.',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onOpenVerifyPage,
                  icon: const Icon(Icons.receipt_long_outlined, size: 16),
                  label: const Text('View Receipt'),
                ),
                if (modified)
                  FilledButton.icon(
                    onPressed: onRequest,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Request Updated Verification'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RequestVerificationDialog extends StatefulWidget {
  const _RequestVerificationDialog({
    required this.state,
    required this.project,
    required this.roleType,
  });

  final AppState state;
  final ServiceProject project;
  final String roleType;

  @override
  State<_RequestVerificationDialog> createState() =>
      _RequestVerificationDialogState();
}

class _RequestVerificationDialogState
    extends State<_RequestVerificationDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _orgCtrl;
  late final TextEditingController _emailCtrl;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    final isSteward = widget.roleType == VerificationRequest.roleSteward;
    _nameCtrl = TextEditingController(
      text: isSteward ? p.stewardName : p.advisorName,
    );
    _titleCtrl = TextEditingController(
      text: isSteward ? p.stewardRole : p.advisorRole,
    );
    _orgCtrl = TextEditingController(
      text: isSteward
          ? (p.stewardOrg.isNotEmpty ? p.stewardOrg : p.partnerOrg)
          : 'High School Guidance / Faculty',
    );
    _emailCtrl = TextEditingController(
      text: isSteward ? p.stewardEmail : p.advisorEmail,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _titleCtrl.dispose();
    _orgCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter the verifier’s full name.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final created = await widget.state.createVerificationRequest(
        project: widget.project,
        verifierRoleType: widget.roleType,
        verifierName: _nameCtrl.text.trim(),
        verifierTitle: _titleCtrl.text.trim(),
        verifierOrg: _orgCtrl.text.trim(),
        verifierEmail: _emailCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSteward = widget.roleType == VerificationRequest.roleSteward;
    return AlertDialog(
      title: Text(
        isSteward
            ? 'Request Community Steward Verification'
            : 'Request Advisor / Counselor Verification',
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Creates a frozen read-only snapshot of your current project hours, stages, and evidence, plus a single-use magic link valid for 30 days.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Verifier full name',
                  hintText: 'e.g., Ms. Rosa Ortiz',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title / role',
                  hintText: 'e.g., Youth Services Librarian or School Counselor',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _orgCtrl,
                decoration: const InputDecoration(
                  labelText: 'Organization / school',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email address (for mailto draft)',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _submit,
          icon: const Icon(Icons.link_rounded, size: 17),
          label: Text(_saving ? 'Creating...' : 'Generate Verification Link'),
        ),
      ],
    );
  }
}
