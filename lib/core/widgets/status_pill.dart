import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.status,
    this.labelOverride,
    this.compact = false,
  });

  final String status;
  final String? labelOverride;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final _PillStyle style = _resolveStyle(context, normalized);
    final displayText = labelOverride ?? style.defaultLabel;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: style.color.withAlpha(28),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.color.withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: style.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            displayText,
            style: TextStyle(
              color: style.color,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  _PillStyle _resolveStyle(BuildContext context, String key) {
    switch (key) {
      case 'approved':
      case 'completed':
        return const _PillStyle(AppColors.success, 'Approved');
      case 'submitted':
      case 'in_progress':
        return const _PillStyle(AppColors.info, 'Submitted');
      case 'pending':
        return const _PillStyle(AppColors.warning, 'Pending');
      case 'blocked':
        return const _PillStyle(AppColors.danger, 'Blocked');
      case 'required':
        return const _PillStyle(AppColors.primary, 'Required');
      case 'elective':
        return const _PillStyle(AppColors.secondary, 'Elective');
      case 'not_started':
        return const _PillStyle(AppColors.lightMuted, 'Not Started');
      case 'draft':
      default:
        return const _PillStyle(AppColors.warning, 'Draft');
    }
  }
}

class _PillStyle {
  const _PillStyle(this.color, this.defaultLabel);
  final Color color;
  final String defaultLabel;
}
