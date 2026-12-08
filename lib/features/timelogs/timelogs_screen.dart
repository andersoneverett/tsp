import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class TimeLogsScreen extends StatelessWidget {
  const TimeLogsScreen({super.key});

  Future<void> _editNoteDialog(
    BuildContext context,
    AppState state,
    TimeLogPeriod period,
    int index,
    TimeLogEntry entry,
  ) async {
    final ctrl = TextEditingController(text: entry.note ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(
            'Daily Note — ${DateFormat.MMMEd().format(entry.date)}',
          ),
          content: TextField(
            controller: ctrl,
            maxLines: 3,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Brief note (e.g., transit delay, event prep)...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(ctrl.text),
              child: const Text('Save Note'),
            ),
          ],
        );
      },
    );
    ctrl.dispose();
    if (saved != null) {
      final trimmed = saved.trim();
      state.updateTimeLogEntry(
        period.id,
        index,
        entry.copyWith(
          note: trimmed.isEmpty ? null : trimmed,
          clearNote: trimmed.isEmpty,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final periods = state.visibleTimeLogs;
    final period = state.selectedTimeLog;
    final theme = Theme.of(context);

    if (period == null) {
      return const Center(child: Text('No time log periods available.'));
    }

    final isEditable = period.status == 'draft' && !state.isSupervisorView;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period selector & Header Card
              TspCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 700;

                        final periodSelector = DropdownButtonFormField<String>(
                          key: ValueKey(period.id),
                          initialValue: period.id,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Reporting Period',
                          ),
                          items: [
                            for (final p in periods)
                              DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${state.isSupervisorView ? "${p.memberName} • " : ""}'
                                  '${DateFormat.MMMd().format(p.startDate)}–${DateFormat.yMMMd().format(p.endDate)} '
                                  '(${p.status.toUpperCase()})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (id) {
                            if (id != null) state.selectTimeLogPeriod(id);
                          },
                        );

                        final headerMeta = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusPill(status: period.status),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    period.slotType,
                                    style: theme.textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${period.memberName} — ${period.positionTitle}',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Supervisor: ${period.supervisorName} • ${period.cohortTrack}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        );

                        final ring = ProgressRing(
                          progress: period.commitmentPercent,
                          size: 74,
                          color: AppColors.primary,
                        );

                        if (isNarrow) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              periodSelector,
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(child: headerMeta),
                                  const SizedBox(width: 12),
                                  ring,
                                ],
                              ),
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(flex: 5, child: headerMeta),
                            const SizedBox(width: 16),
                            Expanded(flex: 4, child: periodSelector),
                            const SizedBox(width: 18),
                            ring,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if (isEditable)
                          OutlinedButton.icon(
                            onPressed: () {
                              final ok = state.copyPreviousWeekday(period.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Copied previous weekday hours to the next open weekday.'
                                        : 'No blank weekdays left in this period.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.content_copy_rounded, size: 18),
                            label: const Text('Copy Previous Weekday'),
                          ),
                        OutlinedButton.icon(
                          onPressed: () => state.openCopilotWithPrompt(
                            'Summarize my monthly time log hours',
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: const Text('Summarize with AI'),
                        ),
                        if (isEditable)
                          FilledButton.icon(
                            onPressed: () {
                              state.submitTimeLog(period.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Time log submitted for supervisor sign-off!',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text('Submit for Sign-Off'),
                          ),
                        if (state.isSupervisorView &&
                            period.status == 'submitted')
                          FilledButton.icon(
                            onPressed: () {
                              state.approveTimeLog(period.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Approved ${period.memberName}’s time log!',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.verified_outlined, size: 18),
                            label: const Text('Approve Time Log'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Daily Hours Sheet (Responsive Desktop Grid vs Mobile Day Cards)
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 920) {
                    return _DesktopTimeSheet(
                      period: period,
                      isEditable: isEditable,
                      onUpdate: (idx, updated) =>
                          state.updateTimeLogEntry(period.id, idx, updated),
                      onEditNote: (idx, entry) => _editNoteDialog(
                        context,
                        state,
                        period,
                        idx,
                        entry,
                      ),
                    );
                  }
                  return _MobileTimeCards(
                    period: period,
                    isEditable: isEditable,
                    onUpdate: (idx, updated) =>
                        state.updateTimeLogEntry(period.id, idx, updated),
                    onEditNote: (idx, entry) => _editNoteDialog(
                      context,
                      state,
                      period,
                      idx,
                      entry,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Live Rollup Footer
              _TimeRollupFooter(period: period),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopTimeSheet extends StatelessWidget {
  const _DesktopTimeSheet({
    required this.period,
    required this.isEditable,
    required this.onUpdate,
    required this.onEditNote,
  });

  final TimeLogPeriod period;
  final bool isEditable;
  final void Function(int index, TimeLogEntry updated) onUpdate;
  final void Function(int index, TimeLogEntry entry) onEditNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TspCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(18),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 22,
                  child: Text(
                    'Date',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                  ),
                ),
                Expanded(
                  flex: 12,
                  child: Center(
                    child: Text(
                      'Placement',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ),
                Expanded(
                  flex: 12,
                  child: Center(
                    child: Text(
                      'Project/TSP',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ),
                Expanded(
                  flex: 12,
                  child: Center(
                    child: Text(
                      'Fundraising',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ),
                Expanded(
                  flex: 12,
                  child: Center(
                    child: Text(
                      'Service Day',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ),
                Expanded(
                  flex: 12,
                  child: Center(
                    child: Text(
                      'Training',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ),
                Expanded(
                  flex: 20,
                  child: Center(
                    child: Text(
                      'Flags & Note',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ),
                SizedBox(
                  width: 68,
                  child: Text(
                    'Total',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < period.entries.length; i++) ...[
            if (i > 0) Divider(height: 1, color: theme.dividerColor),
            _DesktopTimeRow(
              entry: period.entries[i],
              isEditable: isEditable,
              onChanged: (updated) => onUpdate(i, updated),
              onEditNote: () => onEditNote(i, period.entries[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _DesktopTimeRow extends StatelessWidget {
  const _DesktopTimeRow({
    required this.entry,
    required this.isEditable,
    required this.onChanged,
    required this.onEditNote,
  });

  final TimeLogEntry entry;
  final bool isEditable;
  final ValueChanged<TimeLogEntry> onChanged;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rowBg = entry.isAbsent
        ? AppColors.danger.withAlpha(14)
        : entry.isWeekend
            ? theme.dividerColor.withAlpha(30)
            : Colors.transparent;

    return Container(
      color: rowBg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEE, MMM d').format(entry.date),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight:
                        entry.isWeekend ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
                if (entry.note != null && entry.note!.isNotEmpty)
                  Text(
                    entry.note!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 12,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _HourInputBox(
                value: entry.placementHours,
                enabled: isEditable && !entry.isAbsent,
                onChanged: (v) => onChanged(entry.copyWith(placementHours: v)),
              ),
            ),
          ),
          Expanded(
            flex: 12,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _HourInputBox(
                value: entry.projectHours,
                enabled: isEditable && !entry.isAbsent,
                onChanged: (v) => onChanged(entry.copyWith(projectHours: v)),
              ),
            ),
          ),
          Expanded(
            flex: 12,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _HourInputBox(
                value: entry.fundraisingHours,
                enabled: isEditable && !entry.isAbsent,
                onChanged: (v) => onChanged(entry.copyWith(fundraisingHours: v)),
              ),
            ),
          ),
          Expanded(
            flex: 12,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _HourInputBox(
                value: entry.serviceDayHours,
                enabled: isEditable && !entry.isAbsent,
                onChanged: (v) => onChanged(entry.copyWith(serviceDayHours: v)),
              ),
            ),
          ),
          Expanded(
            flex: 12,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _HourInputBox(
                value: entry.trainingHours,
                enabled: isEditable && !entry.isAbsent,
                onChanged: (v) => onChanged(entry.copyWith(trainingHours: v)),
              ),
            ),
          ),
          Expanded(
            flex: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _FlagToggle(
                  label: 'Late',
                  active: entry.isLate,
                  activeColor: AppColors.warning,
                  enabled: isEditable,
                  onTap: () => onChanged(entry.copyWith(isLate: !entry.isLate)),
                ),
                const SizedBox(width: 6),
                _FlagToggle(
                  label: 'Absent',
                  active: entry.isAbsent,
                  activeColor: AppColors.danger,
                  enabled: isEditable,
                  onTap: () {
                    final nextAbsent = !entry.isAbsent;
                    onChanged(
                      entry.copyWith(
                        isAbsent: nextAbsent,
                        placementHours: nextAbsent ? 0 : entry.placementHours,
                        projectHours: nextAbsent ? 0 : entry.projectHours,
                        fundraisingHours:
                            nextAbsent ? 0 : entry.fundraisingHours,
                        serviceDayHours:
                            nextAbsent ? 0 : entry.serviceDayHours,
                        trainingHours: nextAbsent ? 0 : entry.trainingHours,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: entry.note ?? 'Add note',
                  visualDensity: VisualDensity.compact,
                  onPressed: isEditable ? onEditNote : null,
                  icon: Icon(
                    entry.note != null && entry.note!.isNotEmpty
                        ? Icons.sticky_note_2
                        : Icons.sticky_note_2_outlined,
                    size: 18,
                    color: entry.note != null && entry.note!.isNotEmpty
                        ? AppColors.primary
                        : null,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 68,
            child: Text(
              '${entry.dailyTotal.toStringAsFixed(1)}h',
              textAlign: TextAlign.right,
              style: theme.textTheme.labelLarge?.copyWith(
                color: entry.dailyTotal > 0 ? theme.colorScheme.primary : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileTimeCards extends StatelessWidget {
  const _MobileTimeCards({
    required this.period,
    required this.isEditable,
    required this.onUpdate,
    required this.onEditNote,
  });

  final TimeLogPeriod period;
  final bool isEditable;
  final void Function(int index, TimeLogEntry updated) onUpdate;
  final void Function(int index, TimeLogEntry entry) onEditNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (var i = 0; i < period.entries.length; i++) ...[
          TspCard(
            padding: const EdgeInsets.all(14),
            color: period.entries[i].isAbsent
                ? AppColors.danger.withAlpha(14)
                : period.entries[i].isWeekend
                    ? theme.dividerColor.withAlpha(24)
                    : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      DateFormat('EEE, MMM d').format(period.entries[i].date),
                      style: theme.textTheme.titleSmall,
                    ),
                    const Spacer(),
                    Text(
                      '${period.entries[i].dailyTotal.toStringAsFixed(1)} hrs',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _LabeledHourInput(
                      label: 'Placement',
                      value: period.entries[i].placementHours,
                      enabled: isEditable && !period.entries[i].isAbsent,
                      onChanged: (v) => onUpdate(
                        i,
                        period.entries[i].copyWith(placementHours: v),
                      ),
                    ),
                    _LabeledHourInput(
                      label: 'Project/TSP',
                      value: period.entries[i].projectHours,
                      enabled: isEditable && !period.entries[i].isAbsent,
                      onChanged: (v) => onUpdate(
                        i,
                        period.entries[i].copyWith(projectHours: v),
                      ),
                    ),
                    _LabeledHourInput(
                      label: 'Fundraising',
                      value: period.entries[i].fundraisingHours,
                      enabled: isEditable && !period.entries[i].isAbsent,
                      onChanged: (v) => onUpdate(
                        i,
                        period.entries[i].copyWith(fundraisingHours: v),
                      ),
                    ),
                    _LabeledHourInput(
                      label: 'Service Day',
                      value: period.entries[i].serviceDayHours,
                      enabled: isEditable && !period.entries[i].isAbsent,
                      onChanged: (v) => onUpdate(
                        i,
                        period.entries[i].copyWith(serviceDayHours: v),
                      ),
                    ),
                    _LabeledHourInput(
                      label: 'Training',
                      value: period.entries[i].trainingHours,
                      enabled: isEditable && !period.entries[i].isAbsent,
                      onChanged: (v) => onUpdate(
                        i,
                        period.entries[i].copyWith(trainingHours: v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _FlagToggle(
                      label: 'Late',
                      active: period.entries[i].isLate,
                      activeColor: AppColors.warning,
                      enabled: isEditable,
                      onTap: () => onUpdate(
                        i,
                        period.entries[i].copyWith(
                          isLate: !period.entries[i].isLate,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _FlagToggle(
                      label: 'Absent',
                      active: period.entries[i].isAbsent,
                      activeColor: AppColors.danger,
                      enabled: isEditable,
                      onTap: () {
                        final nextAbsent = !period.entries[i].isAbsent;
                        onUpdate(
                          i,
                          period.entries[i].copyWith(
                            isAbsent: nextAbsent,
                            placementHours: nextAbsent
                                ? 0
                                : period.entries[i].placementHours,
                            projectHours:
                                nextAbsent ? 0 : period.entries[i].projectHours,
                            fundraisingHours: nextAbsent
                                ? 0
                                : period.entries[i].fundraisingHours,
                            serviceDayHours: nextAbsent
                                ? 0
                                : period.entries[i].serviceDayHours,
                            trainingHours: nextAbsent
                                ? 0
                                : period.entries[i].trainingHours,
                          ),
                        );
                      },
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: isEditable
                          ? () => onEditNote(i, period.entries[i])
                          : null,
                      icon: const Icon(Icons.sticky_note_2_outlined, size: 16),
                      label: Text(
                        period.entries[i].note?.isNotEmpty == true
                            ? 'Edit Note'
                            : 'Add Note',
                      ),
                    ),
                  ],
                ),
                if (period.entries[i].note != null &&
                    period.entries[i].note!.isNotEmpty)
                  Text(
                    period.entries[i].note!,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _LabeledHourInput extends StatelessWidget {
  const _LabeledHourInput({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final double value;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 102,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
          _HourInputBox(value: value, enabled: enabled, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _HourInputBox extends StatefulWidget {
  const _HourInputBox({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final double value;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  State<_HourInputBox> createState() => _HourInputBoxState();
}

class _HourInputBoxState extends State<_HourInputBox> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  String _format(double v) {
    if (v == 0) return '0';
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _format(widget.value));
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _HourInputBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && oldWidget.value != widget.value) {
      final formatted = _format(widget.value);
      if (_controller.text != formatted) {
        _controller.text = formatted;
      }
    }
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      final parsed = double.tryParse(_controller.text.trim()) ?? 0;
      final clamped = parsed.clamp(0.0, 24.0);
      _controller.text = _format(clamped);
      if (clamped != widget.value) {
        widget.onChanged(clamped);
      }
    } else if (_controller.text == '0') {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      textAlign: TextAlign.center,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      decoration: const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      onChanged: (raw) {
        final parsed = double.tryParse(raw.trim());
        if (parsed != null && parsed >= 0 && parsed <= 24) {
          widget.onChanged(parsed);
        }
      },
    );
  }
}

class _FlagToggle extends StatelessWidget {
  const _FlagToggle({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color activeColor;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? activeColor.withAlpha(30) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? activeColor : theme.dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: active ? activeColor : theme.textTheme.bodySmall?.color,
          ),
        ),
      ),
    );
  }
}

class _TimeRollupFooter extends StatelessWidget {
  const _TimeRollupFooter({required this.period});

  final TimeLogPeriod period;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final rows = [
      (
        'Placement / Core Work',
        period.placementTotal,
        period.priorPlacementHours,
      ),
      ('Project / TSP', period.projectTotal, period.priorProjectHours),
      ('Fundraising', period.fundraisingTotal, period.priorFundraisingHours),
      ('Service Day', period.serviceDayTotal, period.priorServiceDayHours),
      (
        'Training & E-Learning',
        period.trainingTotal,
        period.priorTrainingHours,
      ),
    ];

    return TspCard(
      color: AppColors.primary.withAlpha(10),
      borderColor: AppColors.primary.withAlpha(55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Live Cumulative Rollup', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 38,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 40,
              columns: const [
                DataColumn(label: Text('Category')),
                DataColumn(numeric: true, label: Text('This Period')),
                DataColumn(numeric: true, label: Text('Prior Submitted')),
                DataColumn(numeric: true, label: Text('Cumulative')),
                DataColumn(numeric: true, label: Text('% of Commitment')),
              ],
              rows: [
                for (final row in rows)
                  DataRow(
                    cells: [
                      DataCell(Text(row.$1)),
                      DataCell(Text('${row.$2.toStringAsFixed(1)}h')),
                      DataCell(Text('${row.$3.toStringAsFixed(1)}h')),
                      DataCell(
                        Text(
                          '${(row.$2 + row.$3).toStringAsFixed(1)}h',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(
                        Text(
                          '${period.cumulativePercentFor(row.$2 + row.$3).toStringAsFixed(1)}%',
                        ),
                      ),
                    ],
                  ),
                DataRow(
                  cells: [
                    const DataCell(
                      Text(
                        'TOTAL HOURS',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${period.periodTotal.toStringAsFixed(1)}h',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${period.priorSubmittedTotal.toStringAsFixed(1)}h',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${period.cumulativeTotal.toStringAsFixed(1)}h',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${(period.commitmentPercent * 100).toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
