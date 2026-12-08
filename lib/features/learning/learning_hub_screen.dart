import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class LearningHubScreen extends StatefulWidget {
  const LearningHubScreen({super.key});

  @override
  State<LearningHubScreen> createState() => _LearningHubScreenState();
}

class _LearningHubScreenState extends State<LearningHubScreen> {
  String _selectedTrack = 'All';

  void _showPortfolioSheet(BuildContext context, AppState state) {
    final completedModules =
        state.learningModules.where((m) => m.status == 'completed').toList();
    final placement = state.primaryMemberPlacement;
    final activeLog = state.selectedTimeLog;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        final theme = Theme.of(sheetCtx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_outlined,
                    color: AppColors.primary,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Skills & Impact Portfolio Summary',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Shareable summary for resumes, college applications, and interviews.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TspCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.currentUser.fullName,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (placement != null)
                      Text(
                        '${placement.title} • ${placement.partnerOrg}',
                        style: theme.textTheme.bodySmall,
                      ),
                    const SizedBox(height: 8),
                    if (activeLog != null)
                      Text(
                        'Verified Cumulative Service: ${activeLog.cumulativeTotal.toStringAsFixed(1)} hours',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text('Earned Skill Badges', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (completedModules.isEmpty)
                const Text(
                  'Complete any module to unlock your first verified skill badge.',
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final mod in completedModules)
                      Chip(
                        avatar: const Icon(
                          Icons.verified,
                          size: 16,
                          color: AppColors.success,
                        ),
                        label: Text('${mod.badgeTitle} (${mod.track})'),
                      ),
                  ],
                ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final modules = state.learningModules;
    final tracks = [
      'All',
      ...modules.map((m) => m.track).toSet(),
    ];
    final filtered = _selectedTrack == 'All'
        ? modules
        : modules.where((m) => m.track == _selectedTrack).toList();
    final completedCount =
        modules.where((m) => m.status == 'completed').length;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TspCard(
                color: AppColors.secondary.withAlpha(14),
                borderColor: AppColors.secondary.withAlpha(55),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'E-Learning & Skill-Building Hub',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$completedCount of ${modules.length} modules completed • Sync completed modules directly into your Training & E-Learning time log.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () =>
                                    _showPortfolioSheet(context, state),
                                icon: const Icon(
                                  Icons.workspace_premium_outlined,
                                  size: 18,
                                ),
                                label: const Text('Skills & Impact Portfolio'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => state.openCopilotWithPrompt(
                                  'How can I apply Civic Leadership at my partner org?',
                                ),
                                icon: const Icon(Icons.auto_awesome, size: 18),
                                label: const Text('AI Study Buddy'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    ProgressRing(
                      progress: state.overallLearningProgress,
                      size: 74,
                      color: AppColors.secondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Track filter chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final track in tracks)
                    ChoiceChip(
                      label: Text(track),
                      selected: _selectedTrack == track,
                      onSelected: (_) => setState(() => _selectedTrack = track),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Module catalog grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 820 ? 2 : 1;
                  const spacing = 14.0;
                  final cardWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final mod in filtered)
                        SizedBox(
                          width: cardWidth,
                          child: _ModuleCatalogCard(
                            module: mod,
                            onOpen: () => context.go('/learning/${mod.id}'),
                            onSyncHours: () {
                              final ok = state.syncModuleHoursToTimeLog(mod.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Added ${mod.durationHours}h to your draft Training & E-Learning time log!'
                                        : 'Module hours already synced or no draft time log available.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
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

class _ModuleCatalogCard extends StatelessWidget {
  const _ModuleCatalogCard({
    required this.module,
    required this.onOpen,
    required this.onSyncHours,
  });

  final LearningModule module;
  final VoidCallback onOpen;
  final VoidCallback onSyncHours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isComplete = module.status == 'completed';

    return TspCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                status: module.isRequired ? 'required' : 'elective',
                compact: true,
              ),
              const SizedBox(width: 8),
              Text(module.track, style: theme.textTheme.bodySmall),
              const Spacer(),
              const Icon(Icons.timer_outlined, size: 15),
              const SizedBox(width: 4),
              Text(
                '${module.durationMinutes} min',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(module.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            module.description,
            style: theme.textTheme.bodyMedium,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: module.progressPercent,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.secondary.withAlpha(24),
                    color: isComplete
                        ? AppColors.success
                        : theme.colorScheme.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${module.completedLessonsCount}/${module.lessons.length} lessons',
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isComplete) ...[
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(
                      Icons.verified,
                      color: AppColors.success,
                      size: 16,
                    ),
                    label: Text(
                      module.badgeTitle,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  if (!module.hoursSyncedToTimeLog)
                    OutlinedButton.icon(
                      onPressed: onSyncHours,
                      icon: const Icon(Icons.sync, size: 16),
                      label: Text('Sync ${module.durationHours}h'),
                    )
                  else
                    const Text(
                      'Synced to Log ✓',
                      style: TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                ] else ...[
                  Text(
                    'Badge: ${module.badgeTitle}',
                    style: theme.textTheme.bodySmall,
                  ),
                  FilledButton.tonal(
                    onPressed: onOpen,
                    child: Text(
                      module.status == 'not_started' ? 'Start' : 'Continue',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
