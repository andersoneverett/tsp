import 'dart:async';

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
  Timer? _debounceTimer;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;
  bool _showSavedBadge = false;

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
      _debounceTimer?.cancel();
      _isSaving = false;
      _hasUnsavedChanges = false;
      _showSavedBadge = false;
      for (final ctrl in _controllers.values) {
        ctrl.dispose();
      }
      _controllers.clear();
      _initControllers();
    } else if (!_hasUnsavedChanges) {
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
    _debounceTimer?.cancel();
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _scheduleAutoSave() {
    _debounceTimer?.cancel();
    setState(() {
      _hasUnsavedChanges = true;
      _isSaving = true;
      _showSavedBadge = false;
    });
    _debounceTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      _persistResponses(showSnackBar: false);
    });
  }

  void _persistResponses({required bool showSnackBar}) {
    _debounceTimer?.cancel();
    final state = AppStateScope.read(context);
    final payload = <String, String>{};
    _controllers.forEach((key, ctrl) {
      payload[key] = ctrl.text.trim();
    });
    state.saveProjectConceptResponse(
      widget.project.id,
      widget.concept.id,
      payload,
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _hasUnsavedChanges = false;
      _showSavedBadge = true;
    });
    if (showSnackBar) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved "${widget.concept.title}" responses to ${widget.project.title}!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.concept;
    final isSaved = widget.project.isConceptSaved(c.id);

    return TspCard(
      color: isSaved
          ? const Color(0xFFF0FDFA)
          : const Color(0xFFF7FBFF),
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
                        ? const Color(0xFFCCFBF1)
                        : AppColors.brandBlue.withAlpha(55),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.lightText, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSaved ? Icons.check_circle : Icons.lightbulb_outline,
                        size: 15,
                        color: isSaved
                            ? AppColors.secondary
                            : AppColors.lightText,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isSaved ? 'SAVED TO PROJECT' : c.readTime.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.lightText,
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
                color: AppColors.lightSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.lightText, width: 1.5),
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
                onChanged: (_) => _scheduleAutoSave(),
                decoration: InputDecoration(hintText: prompt.hint),
              ),
              const SizedBox(height: 12),
            ],
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _persistResponses(showSnackBar: true),
                  icon: const Icon(Icons.save_outlined, size: 17),
                  label: const Text('Save to Project'),
                ),
                if (_isSaving)
                  _SaveStatusBadge(
                    label: 'Saving...',
                    backgroundColor: AppColors.civicGold.withAlpha(90),
                    icon: Icons.sync,
                  )
                else if (_showSavedBadge || isSaved)
                  const _SaveStatusBadge(
                    label: 'All changes saved',
                    backgroundColor: Color(0xFFCCFBF1),
                    icon: Icons.cloud_done_outlined,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SaveStatusBadge extends StatelessWidget {
  const _SaveStatusBadge({
    required this.label,
    required this.backgroundColor,
    required this.icon,
  });

  final String label;
  final Color backgroundColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.lightText, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.lightText),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: AppColors.lightText,
            ),
          ),
        ],
      ),
    );
  }
}
