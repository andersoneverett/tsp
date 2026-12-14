import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Marks a heading in the Flutter semantics tree so screen reader users can
/// navigate cleanly by headings.
class TspHeading extends StatelessWidget {
  const TspHeading(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}

/// Neo-brutalist `tsp` brand mark badge. Hidden from screen readers by default
/// when paired immediately with `"TSP Workspace"` or `"Teen Service Project"`.
class TspBrandMark extends StatelessWidget {
  const TspBrandMark({
    super.key,
    this.fontSize = 16,
    this.horizontalPadding = 10,
    this.verticalPadding = 4,
    this.excludeFromSemantics = true,
  });

  final double fontSize;
  final double horizontalPadding;
  final double verticalPadding;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.brandBlue,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.lightText, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.lightText,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Text(
        'tsp',
        style: TextStyle(
          fontFamily: 'Carter One',
          color: AppColors.lightText,
          fontSize: fontSize,
          height: 1.1,
        ),
      ),
    );

    if (excludeFromSemantics) {
      return ExcludeSemantics(child: badge);
    }
    return Semantics(
      label: 'Teen Service Project',
      image: true,
      child: ExcludeSemantics(child: badge),
    );
  }
}

/// Renders two form controls side by side on wide viewports at normal text scale
/// and stacks them vertically on narrow screens or large accessibility text scaling.
class TspResponsivePair extends StatelessWidget {
  const TspResponsivePair({
    super.key,
    required this.first,
    required this.second,
    this.spacing = 12,
    this.breakpoint = 440,
    this.firstFlex = 1,
    this.secondFlex = 1,
  });

  final Widget first;
  final Widget second;
  final double spacing;
  final double breakpoint;
  final int firstFlex;
  final int secondFlex;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically =
            constraints.maxWidth < breakpoint || textScale > 1.35;
        if (stackVertically) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              SizedBox(height: spacing),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: firstFlex, child: first),
            SizedBox(width: spacing),
            Expanded(flex: secondFlex, child: second),
          ],
        );
      },
    );
  }
}
