import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'tsp_card.dart';

class EmbeddedConceptCard extends StatefulWidget {
  const EmbeddedConceptCard({
    super.key,
    required this.concept,
    required this.project,
    this.initiallyExpanded = false,
  });

  final ConceptCardDefinition concept;
  final ServiceProject project;
  final bool initiallyExpanded;

  @override
  State<EmbeddedConceptCard> createState() => _EmbeddedConceptCardState();
}

class _EmbeddedConceptCardState extends State<EmbeddedConceptCard> {
  late bool _expanded;
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _initControllers();
  }

  void _initControllers() {
    final saved = widget.project.responsesForConcept(widget.concept.id);
    for (final prompt in widget.concept.prompts) {
      _controllers[prompt.key] = TextEditingController(
        text: saved[prompt.key] ?? '',
      );
    }
  }

  @override
  void didUpdateWidget(covariant EmbeddedConceptCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.id != widget.project.id ||
        oldWidget.concept.id != widget.concept.id) {
      for (final ctrl in _controllers.values) {
        ctrl.dispose();
      }
      _controllers.clear();
      _initControllers();
    } else {
      final saved = widget.project.responsesForConcept(widget.concept.id);
      for (final prompt in widget.concept.prompts) {
        final ctrl = _controllers[prompt.key];
        final nextText = saved[prompt.key] ?? '';
        if (ctrl != null && ctrl.text != nextText) {
          ctrl.text = nextText;
        }
      }
    }
  }

  @override
  void dispose() {
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.read(context);
    final theme = Theme.of(context);
    final c = widget.concept;
    final isSaved = widget.project.isConceptSaved(c.id);

    return TspCard(
      color: isSaved
          ? AppColors.secondary.withAlpha(14)
          : AppColors.brandBlue.withAlpha(14),
      borderColor: isSaved
          ? AppColors.secondary.withAlpha(85)
          : AppColors.brandBlue.withAlpha(85),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSaved
                        ? AppColors.secondary.withAlpha(30)
                        : AppColors.brandBlue.withAlpha(36),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSaved ? Icons.check_circle : Icons.lightbulb_outline,
                        size: 15,
                        color: isSaved
                            ? AppColors.secondary
                            : AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isSaved ? 'SAVED TO PROJECT' : c.readTime.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isSaved
                              ? AppColors.secondary
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(c.title, style: theme.textTheme.titleMedium),
                ),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 22,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(c.tagline, style: theme.textTheme.bodyMedium),
          if (_expanded) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Text(c.explainer, style: theme.textTheme.bodySmall),
            ),
            const SizedBox(height: 14),
            for (final prompt in c.prompts) ...[
              Text(prompt.label, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              TextField(
                controller: _controllers[prompt.key],
                maxLines: 2,
                decoration: InputDecoration(hintText: prompt.hint),
              ),
              const SizedBox(height: 12),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () {
                    final payload = <String, String>{};
                    _controllers.forEach((key, ctrl) {
                      payload[key] = ctrl.text.trim();
                    });
                    state.saveProjectConceptResponse(
                      widget.project.id,
                      c.id,
                      payload,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Saved "${c.title}" responses to ${widget.project.title}!',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.save_outlined, size: 17),
                  label: const Text('Save to Project'),
                ),
                OutlinedButton.icon(
                  onPressed: () => state.openCopilotWithPrompt(c.aiCoachPrompt),
                  icon: const Icon(Icons.auto_awesome, size: 17),
                  label: const Text('Coach Me with AI'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
