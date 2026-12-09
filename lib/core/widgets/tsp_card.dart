import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class TspCard extends StatelessWidget {
  const TspCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color,
    this.borderColor,
    this.borderRadius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final bgColor = color ?? theme.colorScheme.surface;
    final stroke =
        borderColor ?? (isLight ? AppColors.lightText : theme.dividerColor);

    final content = Padding(padding: padding, child: child);

    final cardMaterial = Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(color: stroke, width: isLight ? 2.5 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(onTap: onTap, child: content)
          : content,
    );

    if (!isLight) {
      return cardMaterial;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.lightText,
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: cardMaterial,
    );
  }
}
