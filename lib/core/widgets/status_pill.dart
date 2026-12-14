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
    final _PillStyle style = _resolveStyle(normalized);
    final displayText = labelOverride ?? style.defaultLabel;

    return Semantics(
      label: 'Status: $displayText',
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 3 : 5,
          ),
          decoration: BoxDecoration(
            color: style.tintColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.lightText, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                style.icon,
                size: compact ? 11 : 13,
                color: style.color,
              ),
              const SizedBox(width: 5),
              Text(
                displayText,
                style: TextStyle(
                  color: style.color,
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _PillStyle _resolveStyle(String key) {
    switch (key) {
      case 'completed':
      case 'done':
        return const _PillStyle(
          color: AppColors.success,
          tintColor: Color(0xFFDCFCE7),
          icon: Icons.check_circle_outline,
          defaultLabel: 'Completed',
        );
      case 'active':
      case 'in_progress':
        return const _PillStyle(
          color: AppColors.primary,
          tintColor: Color(0xFFE0F2FE),
          icon: Icons.bolt_rounded,
          defaultLabel: 'Active',
        );
      case 'pending':
        return const _PillStyle(
          color: AppColors.warning,
          tintColor: Color(0xFFFEF3C7),
          icon: Icons.schedule_outlined,
          defaultLabel: 'Optional',
        );
      case 'blocked':
        return const _PillStyle(
          color: AppColors.danger,
          tintColor: Color(0xFFFEE2E2),
          icon: Icons.error_outline,
          defaultLabel: 'Blocked',
        );
      case 'not_started':
        return const _PillStyle(
          color: AppColors.lightMuted,
          tintColor: Color(0xFFE2E8F0),
          icon: Icons.radio_button_unchecked,
          defaultLabel: 'Not Started',
        );
      case 'draft':
      default:
        return const _PillStyle(
          color: AppColors.tertiary,
          tintColor: Color(0xFFFEF3C7),
          icon: Icons.edit_note,
          defaultLabel: 'Draft',
        );
    }
  }
}

class _PillStyle {
  const _PillStyle({
    required this.color,
    required this.tintColor,
    required this.icon,
    required this.defaultLabel,
  });
  final Color color;
  final Color tintColor;
  final IconData icon;
  final String defaultLabel;
}
