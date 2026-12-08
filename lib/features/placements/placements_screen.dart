import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class PlacementsScreen extends StatefulWidget {
  const PlacementsScreen({super.key});

  @override
  State<PlacementsScreen> createState() => _PlacementsScreenState();
}

class _PlacementsScreenState extends State<PlacementsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _statusFilter = 'all';
  String _cohortFilter = 'all';
  String _issueFilter = 'all';
  bool _showDesktopFilters = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Placement> _filterPlacements(List<Placement> all) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return all.where((p) {
      if (_statusFilter != 'all' && p.status != _statusFilter) return false;
      if (_cohortFilter != 'all' && p.programCohort != _cohortFilter) {
        return false;
      }
      if (_issueFilter != 'all' && !p.issueAreas.contains(_issueFilter)) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay =
            '${p.title} ${p.partnerOrg} ${p.memberName} ${p.supervisorName} ${p.issueAreas.join(' ')}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  void _openMobileFilterSheet(List<String> cohorts, List<String> issues) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: SingleChildScrollView(
                child: _FilterControls(
                  statusFilter: _statusFilter,
                  cohortFilter: _cohortFilter,
                  issueFilter: _issueFilter,
                  cohorts: cohorts,
                  issues: issues,
                  onStatusChanged: (v) {
                    setState(() => _statusFilter = v);
                    setModalState(() {});
                  },
                  onCohortChanged: (v) {
                    setState(() => _cohortFilter = v);
                    setModalState(() {});
                  },
                  onIssueChanged: (v) {
                    setState(() => _issueFilter = v);
                    setModalState(() {});
                  },
                  onClear: () {
                    setState(() {
                      _statusFilter = 'all';
                      _cohortFilter = 'all';
                      _issueFilter = 'all';
                    });
                    setModalState(() {});
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final all = state.placements;
    final cohorts = all.map((e) => e.programCohort).toSet().toList()..sort();
    final issues = all.expand((e) => e.issueAreas).toSet().toList()..sort();
    final filtered = _filterPlacements(all);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 840;

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isWide && _showDesktopFilters) ...[
                SizedBox(
                  width: 270,
                  child: SingleChildScrollView(
                    child: TspCard(
                      padding: const EdgeInsets.all(16),
                      child: _FilterControls(
                        statusFilter: _statusFilter,
                        cohortFilter: _cohortFilter,
                        issueFilter: _issueFilter,
                        cohorts: cohorts,
                        issues: issues,
                        onStatusChanged: (v) =>
                            setState(() => _statusFilter = v),
                        onCohortChanged: (v) =>
                            setState(() => _cohortFilter = v),
                        onIssueChanged: (v) =>
                            setState(() => _issueFilter = v),
                        onClear: () => setState(() {
                          _statusFilter = 'all';
                          _cohortFilter = 'all';
                          _issueFilter = 'all';
                        }),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText:
                                  'Search positions, partner orgs, members, or issue areas...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        setState(() {});
                                      },
                                      icon: const Icon(Icons.close),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            if (isWide) {
                              setState(
                                () => _showDesktopFilters = !_showDesktopFilters,
                              );
                            } else {
                              _openMobileFilterSheet(cohorts, issues);
                            }
                          },
                          icon: const Icon(Icons.tune, size: 18),
                          label: Text(
                            isWide
                                ? (_showDesktopFilters
                                    ? 'Hide Filters'
                                    : 'Filters')
                                : 'Filters',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                              child: TspCard(
                                child: Text(
                                  'No placements match the active filters.',
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final placement = filtered[index];
                                return _PlacementCard(
                                  placement: placement,
                                  onTap: () => context.go(
                                    '/placements/${placement.id}',
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterControls extends StatelessWidget {
  const _FilterControls({
    required this.statusFilter,
    required this.cohortFilter,
    required this.issueFilter,
    required this.cohorts,
    required this.issues,
    required this.onStatusChanged,
    required this.onCohortChanged,
    required this.onIssueChanged,
    required this.onClear,
  });

  final String statusFilter;
  final String cohortFilter;
  final String issueFilter;
  final List<String> cohorts;
  final List<String> issues;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String> onCohortChanged;
  final ValueChanged<String> onIssueChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Filters', style: theme.textTheme.titleMedium),
            const Spacer(),
            TextButton(onPressed: onClear, child: const Text('Reset')),
          ],
        ),
        const SizedBox(height: 10),
        Text('Status', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in const [
              ('all', 'All'),
              ('approved', 'Approved'),
              ('pending', 'Pending'),
              ('completed', 'Completed'),
            ])
              ChoiceChip(
                label: Text(item.$2),
                selected: statusFilter == item.$1,
                onSelected: (_) => onStatusChanged(item.$1),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Program Year / Cohort', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: ValueKey(cohortFilter),
          initialValue: cohortFilter,
          isExpanded: true,
          items: [
            const DropdownMenuItem(value: 'all', child: Text('All Cohorts')),
            for (final c in cohorts)
              DropdownMenuItem(value: c, child: Text(c)),
          ],
          onChanged: (v) {
            if (v != null) onCohortChanged(v);
          },
        ),
        const SizedBox(height: 16),
        Text('Issue Area', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All Areas'),
              selected: issueFilter == 'all',
              onSelected: (_) => onIssueChanged('all'),
            ),
            for (final area in issues)
              ChoiceChip(
                label: Text(area),
                selected: issueFilter == area,
                onSelected: (_) => onIssueChanged(area),
              ),
          ],
        ),
      ],
    );
  }
}

class _PlacementCard extends StatelessWidget {
  const _PlacementCard({required this.placement, required this.onTap});

  final Placement placement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (placement.overallObjectiveProgress * 100).round();

    return TspCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(status: placement.status),
              const SizedBox(width: 8),
              Text(placement.programCohort, style: theme.textTheme.bodySmall),
              const Spacer(),
              const Icon(Icons.chevron_right),
            ],
          ),
          const SizedBox(height: 10),
          Text(placement.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${placement.partnerOrg} • Member: ${placement.memberName} • Supervisor: ${placement.supervisorName}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Term: ${DateFormat.yMMMd().format(placement.startDate)} – ${DateFormat.yMMMd().format(placement.endDate)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final area in placement.issueAreas)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    area,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: placement.overallObjectiveProgress,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.secondary.withAlpha(28),
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${placement.objectives.length} Objectives • $pct%',
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
