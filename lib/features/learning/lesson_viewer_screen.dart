import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';

class LessonViewerScreen extends StatefulWidget {
  const LessonViewerScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  State<LessonViewerScreen> createState() => _LessonViewerScreenState();
}

class _LessonViewerScreenState extends State<LessonViewerScreen> {
  int _lessonIndex = 0;
  int? _selectedOption;
  bool _quizChecked = false;
  late TextEditingController _reflectionCtrl;
  String _loadedLessonId = '';

  @override
  void initState() {
    super.initState();
    _reflectionCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    AppStateScope.read(context).setActiveModuleId(widget.moduleId);
  }

  @override
  void dispose() {
    _reflectionCtrl.dispose();
    super.dispose();
  }

  void _syncLessonController(String lessonId, String? existingNote) {
    if (_loadedLessonId == lessonId) return;
    _loadedLessonId = lessonId;
    _reflectionCtrl.text = existingNote ?? '';
    _selectedOption = null;
    _quizChecked = false;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final module = state.moduleById(widget.moduleId);
    final theme = Theme.of(context);

    if (module == null || module.lessons.isEmpty) {
      return Center(
        child: TspCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Learning module not found.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/learning'),
                child: const Text('Back to E-Learning Hub'),
              ),
            ],
          ),
        ),
      );
    }

    final safeIndex = _lessonIndex.clamp(0, module.lessons.length - 1);
    final lesson = module.lessons[safeIndex];
    _syncLessonController(lesson.id, lesson.userReflectionNote);
    final isModuleDone = module.status == 'completed';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => context.go('/learning'),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Back to E-Learning Hub'),
              ),
              const SizedBox(height: 8),
              TspCard(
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
                        Text(
                          '${(module.progressPercent * 100).round()}% complete',
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(module.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: module.progressPercent,
                        minHeight: 8,
                        backgroundColor:
                            theme.colorScheme.secondary.withAlpha(24),
                        color: isModuleDone
                            ? AppColors.success
                            : theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < module.lessons.length; i++)
                          ChoiceChip(
                            avatar: Icon(
                              module.lessons[i].completed
                                  ? Icons.check_circle
                                  : Icons.play_circle_outline,
                              size: 16,
                              color: module.lessons[i].completed
                                  ? AppColors.success
                                  : null,
                            ),
                            label: Text('Lesson ${i + 1}'),
                            selected: safeIndex == i,
                            onSelected: (_) {
                              setState(() {
                                _lessonIndex = i;
                                _loadedLessonId = '';
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (isModuleDone) ...[
                TspCard(
                  color: AppColors.success.withAlpha(18),
                  borderColor: AppColors.success.withAlpha(75),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium,
                        color: AppColors.success,
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Badge Unlocked: ${module.badgeTitle}',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sync your ${module.durationHours} hrs directly into your Training & E-Learning time log.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: module.hoursSyncedToTimeLog
                            ? null
                            : () {
                                final ok =
                                    state.syncModuleHoursToTimeLog(module.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? 'Logged ${module.durationHours}h to Training & E-Learning!'
                                          : 'Already synced or no draft time log found.',
                                    ),
                                  ),
                                );
                              },
                        icon: const Icon(Icons.sync, size: 18),
                        label: Text(
                          module.hoursSyncedToTimeLog
                              ? 'Synced to Log'
                              : 'Sync ${module.durationHours}h to Log',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Lesson Content Card
              TspCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(24),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Lesson ${safeIndex + 1} • ${lesson.durationMinutes} min',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: () => state.openCopilotWithPrompt(
                            'Summarize key takeaways from "${lesson.title}" and suggest how to apply it at my partner site.',
                            moduleId: module.id,
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 17),
                          label: const Text('Ask AI Study Buddy'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(lesson.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 10),
                    Text(lesson.summary, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    Text('Key Takeaways', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final pt in lesson.keyPoints)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(pt, style: theme.textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 28),

                    // Knowledge Check Quiz
                    Text(
                      'Quick Knowledge Check',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lesson.quiz.question,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RadioGroup<int>(
                      groupValue: _selectedOption,
                      onChanged: (val) {
                        setState(() {
                          _selectedOption = val;
                          _quizChecked = false;
                        });
                      },
                      child: Column(
                        children: [
                          for (var optIdx = 0;
                              optIdx < lesson.quiz.options.length;
                              optIdx++)
                            RadioListTile<int>(
                              contentPadding: EdgeInsets.zero,
                              value: optIdx,
                              title: Text(lesson.quiz.options[optIdx]),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton(
                      onPressed: _selectedOption == null
                          ? null
                          : () => setState(() => _quizChecked = true),
                      child: const Text('Check Answer'),
                    ),
                    if (_quizChecked && _selectedOption != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (_selectedOption == lesson.quiz.correctIndex
                                  ? AppColors.success
                                  : AppColors.warning)
                              .withAlpha(22),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _selectedOption == lesson.quiz.correctIndex
                                  ? Icons.check_circle
                                  : Icons.info_outline,
                              color: _selectedOption == lesson.quiz.correctIndex
                                  ? AppColors.success
                                  : AppColors.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(lesson.quiz.explanation)),
                          ],
                        ),
                      ),
                    ],
                    const Divider(height: 28),

                    // Applied Reflection Prompt
                    Text(
                      'Applied Reflection (Connect to Your Site)',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(lesson.appliedPrompt, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _reflectionCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Jot down how you’ll apply this idea...',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (lesson.completed)
                          const StatusPill(
                            status: 'completed',
                            labelOverride: 'Lesson Completed',
                          ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: () {
                            state.completeLesson(
                              module.id,
                              lesson.id,
                              reflectionNote: _reflectionCtrl.text.trim(),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Completed "${lesson.title}"!',
                                ),
                              ),
                            );
                            if (safeIndex < module.lessons.length - 1) {
                              setState(() {
                                _lessonIndex = safeIndex + 1;
                                _loadedLessonId = '';
                              });
                            }
                          },
                          icon: const Icon(Icons.check, size: 18),
                          label: Text(
                            safeIndex < module.lessons.length - 1
                                ? 'Complete & Next Lesson'
                                : 'Complete Lesson',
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
