import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/utils/web_print.dart';
import '../../core/widgets/a11y_helpers.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final TextEditingController _signatureCtrl = TextEditingController();
  final TextEditingController _endorsementCtrl = TextEditingController();

  bool _loading = true;
  bool _submitting = false;
  bool _attested = false;
  bool _justVerified = false;
  String? _loadError;
  String? _submitError;
  VerificationRequest? _request;
  bool _didStartLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didStartLoad) {
      _didStartLoad = true;
      _loadVerification();
    }
  }

  @override
  void dispose() {
    _signatureCtrl.dispose();
    _endorsementCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadVerification() async {
    final state = AppStateScope.read(context);
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final fetched = await state.fetchVerificationByToken(widget.token);
      if (!mounted) return;
      setState(() {
        _request = fetched;
        if (fetched != null && _signatureCtrl.text.isEmpty) {
          _signatureCtrl.text = fetched.verifierName;
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Unable to load this verification record.';
        _loading = false;
      });
    }
  }

  Future<void> _submitSignOff(AppState state) async {
    final req = _request;
    if (req == null) return;
    if (!_attested) {
      setState(() {
        _submitError =
            'Please check the attestation box to confirm the service summary above.';
      });
      return;
    }
    if (_signatureCtrl.text.trim().isEmpty) {
      setState(() {
        _submitError = 'Please enter your full name as an electronic signature.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      final updated = await state.completeVerificationSignOff(
        request: req,
        signedName: _signatureCtrl.text.trim(),
        endorsementNote: _endorsementCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _request = updated;
        _submitting = false;
        _justVerified = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = e.toString().replaceFirst('Bad state: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Title(
      title: 'Service Verification — Teen Service Project',
      color: AppColors.primary,
      child: Scaffold(
        backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(theme),
                  const SizedBox(height: 20),
                  if (_loading)
                    const TspCard(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                semanticsLabel: 'Loading verification record',
                              ),
                              SizedBox(height: 14),
                              Text('Loading verification record...'),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (_loadError != null)
                    _buildStatusState(
                      theme: theme,
                      icon: Icons.error_outline,
                      accent: AppColors.danger,
                      title: 'Verification Unavailable',
                      body: _loadError!,
                      action: OutlinedButton.icon(
                        onPressed: _loadVerification,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    )
                  else if (_request == null)
                    _buildStatusState(
                      theme: theme,
                      icon: Icons.link_off_rounded,
                      accent: AppColors.danger,
                      title: 'Verification Link Not Found',
                      body:
                          'This verification link is invalid or has been removed by the student. Ask the student to generate a fresh verification link from TSP Workspace.',
                    )
                  else if (_request!.isPending && _request!.isExpired)
                    _buildStatusState(
                      theme: theme,
                      icon: Icons.schedule_outlined,
                      accent: AppColors.warning,
                      title: 'Verification Link Expired',
                      body:
                          'This verification link expired on ${DateFormat.yMMMd().format(_request!.expiresAt)}. Please ask ${_request!.studentName} to generate a new link from their Verification Packet.',
                    )
                  else ...[
                    _buildSnapshotAndWorkflow(context, state, theme, _request!),
                  ],
                  const SizedBox(height: 24),
                  _buildFooter(theme),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lightText, width: 2.5),
        boxShadow: const [
          BoxShadow(color: AppColors.lightText, offset: Offset(4, 4)),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TspBrandMark(fontSize: 16),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TspHeading(
                      'Service-Learning Verification',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      'Zero-account Community Steward & Advisor sign-off',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const StatusPill(
            status: 'active',
            labelOverride: 'Official TSP Verification',
          ),
        ],
      ),
    );
  }

  Widget _buildStatusState({
    required ThemeData theme,
    required IconData icon,
    required Color accent,
    required String title,
    required String body,
    Widget? action,
  }) {
    return TspCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(child: Icon(icon, color: accent, size: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: TspHeading(title, style: theme.textTheme.headlineSmall),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(body, style: theme.textTheme.bodyMedium),
          if (action != null) ...[
            const SizedBox(height: 16),
            action,
          ],
        ],
      ),
    );
  }

  Widget _buildSnapshotAndWorkflow(
    BuildContext context,
    AppState state,
    ThemeData theme,
    VerificationRequest req,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (req.isVerified) ...[
          TspCard(
            color: const Color(0xFFCCFBF1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ExcludeSemantics(
                          child: Icon(
                            Icons.verified_rounded,
                            color: AppColors.secondary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: TspHeading(
                            _justVerified
                                ? 'Verification Confirmed & Recorded'
                                : 'Service Record Verified',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        final receiptText =
                            'Student: ${req.studentName}\n'
                            'Project: ${req.projectTitle} (${req.partnerOrg})\n'
                            'Term: ${req.dateRange}\n'
                            'Verified Hours: ${req.snapshotTotalHours.toStringAsFixed(1)} hrs\n'
                            'Verified By: ${req.signedName}'
                            '${req.verifierTitle.isNotEmpty ? ', ${req.verifierTitle}' : ''}'
                            '${req.verifierOrg.isNotEmpty ? ' (${req.verifierOrg})' : ''}\n'
                            'Verification ID: ${req.shortId}'
                            '${req.endorsementNote.trim().isNotEmpty ? '\n\nEndorsement Note:\n${req.endorsementNote.trim()}' : ''}';
                        final printed = triggerBrowserPrint(
                          title: 'Service Verification Receipt — ${req.projectTitle}',
                          textContent: receiptText,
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
                const SizedBox(height: 10),
                Text(
                  'Verified by ${req.signedName}'
                  '${req.verifierTitle.isNotEmpty ? ', ${req.verifierTitle}' : ''}'
                  '${req.verifierOrg.isNotEmpty ? ' (${req.verifierOrg})' : ''}'
                  ' on ${DateFormat.yMMMd().format(req.verifiedAt ?? req.createdAt)} • ID: ${req.shortId}',
                  style: theme.textTheme.titleSmall,
                ),
                if (req.endorsementNote.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.lightText,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Endorsement Note',
                          style: theme.textTheme.labelMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          req.endorsementNote.trim(),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Frozen Snapshot Card (read-only)
        TspCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TspHeading(
                    'Frozen Project Verification Snapshot',
                    style: theme.textTheme.titleLarge,
                  ),
                  StatusPill(
                    status: req.isVerified ? 'completed' : 'pending',
                    labelOverride: req.verifierRoleLabel,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Snapshot captured ${DateFormat.yMMMd().format(req.createdAt)} • Token ID: ${req.shortId}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              _SnapshotGrid(req: req),
              const Divider(height: 28),
              Text(
                'Hours Breakdown by Activity Category',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (req.hoursByCategory.isEmpty)
                Text(
                  'No category breakdown logged in this snapshot.',
                  style: theme.textTheme.bodySmall,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in req.hoursByCategory.entries)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warmPaper,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.lightText,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${entry.key}: ${entry.value.toStringAsFixed(1)} hrs',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.lightText,
                          ),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 16),
              Text(
                'Completed ABCD Curriculum Stages (${req.completedStages.length}/4) • ${req.mappedAssetCount} Mapped Community Assets',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (req.completedStages.isEmpty)
                Text(
                  'Curriculum stages still in progress.',
                  style: theme.textTheme.bodySmall,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final stage in req.completedStages)
                      StatusPill(
                        status: 'completed',
                        labelOverride: stage,
                      ),
                  ],
                ),
              if (req.handoffPlanSummary.trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Community Steward & Sustainability Handoff Summary',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warmPaper,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.lightText, width: 1.4),
                  ),
                  child: Text(
                    req.handoffPlanSummary.trim(),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
              if (req.evidenceHighlights.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Documented Evidence Highlights',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                for (final item in req.evidenceHighlights)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: MergeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ExcludeSemantics(child: Text('• ')),
                          Expanded(
                            child: Text(item, style: theme.textTheme.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),

        if (req.isPending) ...[
          const SizedBox(height: 16),
          TspCard(
            color: const Color(0xFFEFF7FF),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TspHeading(
                  'Adult Electronic Sign-Off',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Requested for ${req.verifierName}'
                  '${req.verifierOrg.isNotEmpty ? ' (${req.verifierOrg})' : ''}. No TSP account is required to complete verification.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: _attested,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    'I confirm that ${req.studentName} completed the community service work and hours summarized above.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onChanged: (v) => setState(() => _attested = v ?? false),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _endorsementCtrl,
                  maxLines: 3,
                  maxLength: 600,
                  decoration: const InputDecoration(
                    labelText: 'Endorsement Note (optional)',
                    hintText:
                        'Optional brief feedback on the student’s collaboration, reliability, or community impact...',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _signatureCtrl,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Electronic Signature (Full Name)',
                    hintText: 'Type your full name to sign off',
                  ),
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Text(
                      _submitError!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _submitting ? null : () => _submitSignOff(state),
                  icon: _submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.verified_outlined, size: 18),
                  label: Text(
                    _submitting ? 'Submitting...' : 'Verify & Sign Off',
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Text(
          'Teen Service Project • Student Service-Learning Verification Record',
          style: theme.textTheme.bodySmall,
        ),
        Wrap(
          spacing: 8,
          children: [
            Semantics(
              link: true,
              hint: 'Opens in new window',
              child: TextButton(
                onPressed: () => TspUrls.openExternal(TspUrls.privacy),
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
    );
  }
}

class _SnapshotGrid extends StatelessWidget {
  const _SnapshotGrid({required this.req});

  final VerificationRequest req;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Student', req.studentName),
      ('Service Track', req.serviceTrack),
      ('Project Title', req.projectTitle),
      ('Partner Organization', req.partnerOrg),
      ('Service Term', req.dateRange),
      (
        'Verified Hours Logged',
        '${req.snapshotTotalHours.toStringAsFixed(1)} hours',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCol = constraints.maxWidth >= 560;
        final itemWidth =
            twoCol ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;
        return Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            for (final item in items)
              MergeSemantics(
                child: SizedBox(
                  width: itemWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              letterSpacing: 0.6,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$2.trim().isNotEmpty ? item.$2 : '—',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
