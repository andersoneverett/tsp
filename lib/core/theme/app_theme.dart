import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Canonical neo-brutalist tokens matching teenserviceproject.org
  static const Color brandBlue = Color(0xFF4AA1F2); // Fill behind #0F172A ink (6.52:1)
  static const Color primary = Color(0xFF1A5699); // 7.41:1 on #FFFFFF, 6.57:1 on #F4F1EA
  static const Color secondary = Color(0xFF0B6B63); // 6.37:1 on #FFFFFF, 5.65:1 on #CCFBF1
  static const Color civicGold = Color(0xFFFACC15); // Fill behind #0F172A ink (11.66:1)
  static const Color tertiary = Color(0xFF92400E); // 7.09:1 on #FFFFFF

  static const Color warmPaper = Color(0xFFF4F1EA);
  static const Color slate = Color(0xFF334155);
  static const Color lightBackground = warmPaper;
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = warmPaper;
  static const Color lightBorder = Color(0xFF0F172A);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightMuted = slate;

  static const Color success = Color(0xFF146C37); // 6.50:1 on #FFFFFF
  static const Color warning = Color(0xFF92400E); // 7.09:1 on #FFFFFF
  static const Color danger = Color(0xFFB91C1C); // 6.47:1 on #FFFFFF, 5.98:1 on #EFF7FF
  static const Color info = Color(0xFF1A5699);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => light;

  static ThemeData get light => _buildTheme(highContrast: false);

  static ThemeData get highContrastLight => _buildTheme(highContrast: true);

  static ThemeData _buildTheme({required bool highContrast}) {
    final bgColor = highContrast ? Colors.white : AppColors.warmPaper;
    const surfaceColor = AppColors.lightSurface;
    final inkColor = highContrast ? Colors.black : AppColors.lightText;
    final mutedColor = highContrast ? Colors.black : AppColors.slate;
    final primaryAccent = highContrast ? const Color(0xFF0F3D73) : AppColors.primary;
    final borderThickness = highContrast ? 3.0 : 2.5;

    final colorScheme = ColorScheme.light(
      primary: primaryAccent,
      onPrimary: Colors.white,
      primaryContainer: AppColors.brandBlue,
      onPrimaryContainer: inkColor,
      secondary: highContrast ? const Color(0xFF064E48) : AppColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFCCFBF1),
      onSecondaryContainer: inkColor,
      tertiary: AppColors.civicGold,
      onTertiary: inkColor,
      tertiaryContainer: AppColors.civicGold,
      onTertiaryContainer: inkColor,
      error: highContrast ? const Color(0xFF991B1B) : AppColors.danger,
      onError: Colors.white,
      surface: surfaceColor,
      onSurface: inkColor,
      onSurfaceVariant: mutedColor,
      surfaceContainerLowest: surfaceColor,
      surfaceContainerLow: bgColor,
      surfaceContainer: bgColor,
      surfaceContainerHigh: bgColor,
      surfaceContainerHighest: bgColor,
      outline: inkColor,
      outlineVariant: highContrast ? Colors.black : const Color(0xFF64748B),
      surfaceTint: Colors.transparent,
    );

    WidgetStateProperty<BorderSide?> focusBorder(
      BorderSide defaultSide, {
      double focusedWidth = 3.5,
    }) {
      return WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: primaryAccent, width: focusedWidth);
        }
        return defaultSide;
      });
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      fontFamily: 'Archivo',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgColor,
      canvasColor: surfaceColor,
      dividerColor: inkColor.withAlpha(highContrast ? 160 : 55),
      textTheme: _buildTextTheme(
        baseColor: inkColor,
        mutedColor: mutedColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgColor,
        foregroundColor: inkColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: inkColor, width: borderThickness),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        dragHandleColor: inkColor,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: inkColor, width: borderThickness),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: AppColors.brandBlue.withAlpha(highContrast ? 120 : 80),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: inkColor, width: 1.8),
        ),
        selectedIconTheme: IconThemeData(color: inkColor),
        unselectedIconTheme: IconThemeData(color: mutedColor),
        selectedLabelTextStyle: TextStyle(
          fontFamily: 'Archivo',
          color: inkColor,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: 'Archivo',
          color: mutedColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.brandBlue.withAlpha(highContrast ? 120 : 80),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: inkColor, width: 1.8),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(color: isSelected ? inkColor : mutedColor);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Archivo',
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? inkColor : mutedColor,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: highContrast ? Colors.white : AppColors.warmPaper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: inkColor, width: 1.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: inkColor, width: 1.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryAccent, width: 3.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colorScheme.error, width: 2.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colorScheme.error, width: 3.0),
        ),
        errorStyle: TextStyle(
          color: colorScheme.error,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          foregroundColor: inkColor,
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'Archivo',
            fontWeight: FontWeight.w800,
          ),
        ).copyWith(
          side: focusBorder(
            BorderSide(color: inkColor, width: borderThickness),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: surfaceColor,
          foregroundColor: inkColor,
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'Archivo',
            fontWeight: FontWeight.w700,
          ),
        ).copyWith(
          side: focusBorder(BorderSide(color: inkColor, width: 2.0)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryAccent,
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          textStyle: const TextStyle(
            fontFamily: 'Archivo',
            fontWeight: FontWeight.w700,
          ),
        ).copyWith(
          side: focusBorder(BorderSide.none, focusedWidth: 3.0),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ).copyWith(
          side: focusBorder(BorderSide.none, focusedWidth: 3.0),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          tapTargetSize: MaterialTapTargetSize.padded,
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? AppColors.civicGold
                : surfaceColor;
          }),
          foregroundColor: WidgetStatePropertyAll(inkColor),
          side: focusBorder(BorderSide(color: inkColor, width: 1.8)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Archivo', fontWeight: FontWeight.w700),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceColor,
        selectedColor: AppColors.civicGold,
        secondarySelectedColor: AppColors.civicGold,
        surfaceTintColor: Colors.transparent,
        labelPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        labelStyle: TextStyle(
          fontFamily: 'Archivo',
          fontWeight: FontWeight.w700,
          color: inkColor,
          fontSize: 12.5,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: 'Archivo',
          fontWeight: FontWeight.w800,
          color: inkColor,
          fontSize: 12.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        side: BorderSide(color: inkColor, width: 1.5),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: inkColor,
        contentTextStyle: const TextStyle(
          fontFamily: 'Archivo',
          color: AppColors.warmPaper,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.brandBlue, width: 1.5),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme({
    required Color baseColor,
    required Color mutedColor,
  }) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontFamily: 'Anton',
        fontSize: 28,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        color: baseColor,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 22,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.3,
        color: baseColor,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 18,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.2,
        color: baseColor,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: baseColor,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: baseColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 15,
        height: 1.5,
        color: baseColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 13.5,
        height: 1.5,
        color: baseColor,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 12,
        height: 1.4,
        color: mutedColor,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: baseColor,
      ),
    );
  }
}
