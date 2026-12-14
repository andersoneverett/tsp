import 'dart:async';

import 'package:go_router/go_router.dart';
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
  String? _selectedQuickCheckId;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _initControllers();
    _syncQuickCheckSelection();
  }

  void _initControllers() {
    final saved = widget.project.responsesForConcept(widget.concept.id);
    for (final prompt in widget.concept.prompts) {
      _controllers[prompt.key] = TextEditingController(
        text: saved[prompt.key] ?? '',
      );
    }
  }

  void _syncQuickCheckSelection() {
    if (widget.project.isQuickCheckPassed(widget.concept.id)) {
      for (final opt in widget.concept.quickCheck.options) {
        if (opt.isCorrect) {
          _selectedQuickCheckId = opt.id;
          break;
        }
      }
    } else {
      _selectedQuickCheckId = null;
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
      _syncQuickCheckSelection();
    } else {
      if (!_hasUnsavedChanges) {
        final saved = widget.project.responsesForConcept(widget.concept.id);
        for (final prompt in widget.concept.prompts) {
          final ctrl = _controllers[prompt.key];
          final nextText = saved[prompt.key] ?? '';
          if (ctrl != null && ctrl.text != nextText) {
            ctrl.text = nextText;
          }
        }
      }
      if (widget.project.isQuickCheckPassed(widget.concept.id) &&
          _selectedQuickCheckId == null) {
        _syncQuickCheckSelection();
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

  void _selectQuickCheck(QuickCheckOption opt) {
    setState(() => _selectedQuickCheckId = opt.id);
    if (opt.isCorrect) {
      AppStateScope.read(context).saveProjectConceptResponse(
        widget.project.id,
        widget.concept.id,
        const {'quick_check_passed': 'true'},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.concept;
    final isSaved = widget.project.isConceptSaved(c.id);
    final isQuickCheckPassed = widget.project.isQuickCheckPassed(c.id);
    final promptsUnlocked =
        c.id != ConceptCardCatalog.stage1Foundation || isQuickCheckPassed;

    QuickCheckOption? selectedOption;
    if (_selectedQuickCheckId != null) {
      for (final opt in c.quickCheck.options) {
        if (opt.id == _selectedQuickCheckId) {
          selectedOption = opt;
          break;
        }
      }
    }

    return TspCard(
      color: isSaved ? const Color(0xFFF0FDFA) : const Color(0xFFF7FBFF),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            label:
                '${c.moduleBadge}, ${c.title}, ${isSaved ? 'completed' : 'not started'}',
            hint: _expanded ? 'Collapse lab' : 'Expand lab',
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _expanded = !_expanded),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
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
                                  border: Border.all(
                                    color: AppColors.lightText,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ExcludeSemantics(
                                      child: Icon(
                                        isSaved
                                            ? Icons.check_circle
                                            : Icons.menu_book_outlined,
                                        size: 14,
                                        color: isSaved
                                            ? AppColors.secondary
                                            : AppColors.lightText,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        c.moduleBadge.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.lightText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                c.readTime,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (c.id == ConceptCardCatalog.stage2Assets)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: widget.project.mappedAssets.length >= 5
                                        ? const Color(0xFFCCFBF1)
                                        : AppColors.civicGold,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.lightText,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: Text(
                                    '${widget.project.mappedAssets.length} / 5 Assets Documented',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.lightText,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(c.title, style: theme.textTheme.titleMedium),
                        ],
                      ),
                    ),
                    ExcludeSemantics(
                      child: Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Core Lesson (${c.readTime})',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(c.explainer, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Interactive Quick Check
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warmPaper,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.lightText, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.quickCheck.question,
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: [
                      for (var i = 0; i < c.quickCheck.options.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        _QuickCheckChoiceTile(
                          option: c.quickCheck.options[i],
                          isSelected:
                              _selectedQuickCheckId == c.quickCheck.options[i].id,
                          onTap: () =>
                              _selectQuickCheck(c.quickCheck.options[i]),
                        ),
                      ],
                    ],
                  ),
                  if (selectedOption != null) ...[
                    const SizedBox(height: 10),
                    Semantics(
                      container: true,
                      liveRegion: true,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: selectedOption.isCorrect
                              ? const Color(0xFFCCFBF1)
                              : AppColors.civicGold.withAlpha(110),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.lightText,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                selectedOption.isCorrect
                                    ? Icons.check_circle_outline
                                    : Icons.info_outline,
                                size: 17,
                                color: AppColors.lightText,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                selectedOption.feedback,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.lightText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            if (c.id == ConceptCardCatalog.stage2Assets) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.lightText, width: 1.5),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Text(
                      '5-Bucket Asset Map: ${widget.project.mappedAssets.length} / 5 resources logged',
                      style: theme.textTheme.labelLarge,
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          context.go('/projects/${widget.project.id}?tab=1'),
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('Open 5-Bucket Asset Map'),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),
            if (!promptsUnlocked)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.civicGold.withAlpha(65),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.lightText, width: 1.5),
                ),
                child: const Text(
                  'Pick the asset-based Quick Check answer above to unlock your Stage 1 reflection prompts.',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightText,
                  ),
                ),
              )
            else ...[
              for (final prompt in c.prompts) ...[
                ExcludeSemantics(
                  child: Text(prompt.label, style: theme.textTheme.labelLarge),
                ),
                const SizedBox(height: 6),
                Semantics(
                  label: prompt.label,
                  textField: true,
                  child: TextField(
                    controller: _controllers[prompt.key],
                    maxLines: 2,
                    onChanged: (_) => _scheduleAutoSave(),
                    decoration: InputDecoration(hintText: prompt.hint),
                  ),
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
                    Semantics(
                      container: true,
                      liveRegion: true,
                      child: _SaveStatusBadge(
                        label: 'Saving...',
                        backgroundColor: AppColors.civicGold.withAlpha(90),
                        icon: Icons.sync,
                      ),
                    )
                  else if (_showSavedBadge || isSaved)
                    Semantics(
                      container: true,
                      liveRegion: true,
                      child: const _SaveStatusBadge(
                        label: 'All changes saved',
                        backgroundColor: Color(0xFFCCFBF1),
                        icon: Icons.cloud_done_outlined,
                      ),
                    ),
                ],
              ),
            ],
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

class _QuickCheckChoiceTile extends StatelessWidget {
  const _QuickCheckChoiceTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final QuickCheckOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      selected: isSelected,
      label: option.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: ExcludeSemantics(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.civicGold : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.lightText,
                  width: isSelected ? 2 : 1.5,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 18,
                    color: AppColors.lightText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      option.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.lightText,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
