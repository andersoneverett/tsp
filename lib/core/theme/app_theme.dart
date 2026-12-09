import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Canonical neo-brutalist tokens matching teenserviceproject.org
  static const Color brandBlue = Color(0xFF4AA1F2);
  static const Color primary = Color(0xFF257FD6);
  static const Color secondary = Color(0xFF0D9488);
  static const Color civicGold = Color(0xFFFACC15);
  static const Color tertiary = Color(0xFFD97706);

  static const Color warmPaper = Color(0xFFF4F1EA);
  static const Color slate = Color(0xFF334155);
  static const Color lightBackground = warmPaper;
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = warmPaper;
  static const Color lightBorder = Color(0xFF0F172A);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightMuted = slate;

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => light;

  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.brandBlue,
      onPrimaryContainer: AppColors.lightText,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFCCFBF1),
      onSecondaryContainer: AppColors.lightText,
      tertiary: AppColors.civicGold,
      onTertiary: AppColors.lightText,
      tertiaryContainer: AppColors.civicGold,
      onTertiaryContainer: AppColors.lightText,
      error: AppColors.danger,
      onError: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      onSurfaceVariant: AppColors.slate,
      surfaceContainerLowest: AppColors.lightSurface,
      surfaceContainerLow: AppColors.warmPaper,
      surfaceContainer: AppColors.warmPaper,
      surfaceContainerHigh: AppColors.warmPaper,
      surfaceContainerHighest: AppColors.warmPaper,
      outline: AppColors.lightText,
      outlineVariant: Color(0xFFCBD5E1),
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Archivo',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmPaper,
      canvasColor: AppColors.lightSurface,
      dividerColor: AppColors.lightText.withAlpha(45),
      textTheme: _buildTextTheme(
        baseColor: AppColors.lightText,
        mutedColor: AppColors.slate,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.warmPaper,
        foregroundColor: AppColors.lightText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.lightText, width: 2.5),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        dragHandleColor: AppColors.lightText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: AppColors.lightText, width: 2.5),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.lightSurface,
        indicatorColor: AppColors.brandBlue.withAlpha(70),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.lightText, width: 1.5),
        ),
        selectedIconTheme: const IconThemeData(color: AppColors.lightText),
        unselectedIconTheme: const IconThemeData(color: AppColors.slate),
        selectedLabelTextStyle: const TextStyle(
          fontFamily: 'Archivo',
          color: AppColors.lightText,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: const TextStyle(
          fontFamily: 'Archivo',
          color: AppColors.slate,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.brandBlue.withAlpha(70),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.lightText, width: 1.5),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.lightText : AppColors.slate,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Archivo',
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? AppColors.lightText : AppColors.slate,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.warmPaper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.lightText, width: 1.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.lightText, width: 1.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 2.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          foregroundColor: AppColors.lightText,
          side: const BorderSide(color: AppColors.lightText, width: 2.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'Archivo',
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.lightSurface,
          foregroundColor: AppColors.lightText,
          side: const BorderSide(color: AppColors.lightText, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'Archivo',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            fontFamily: 'Archivo',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? AppColors.civicGold
                : AppColors.lightSurface;
          }),
          foregroundColor: const WidgetStatePropertyAll(AppColors.lightText),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.lightText, width: 1.8),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Archivo', fontWeight: FontWeight.w700),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedColor: AppColors.civicGold,
        secondarySelectedColor: AppColors.civicGold,
        surfaceTintColor: Colors.transparent,
        labelStyle: const TextStyle(
          fontFamily: 'Archivo',
          fontWeight: FontWeight.w700,
          color: AppColors.lightText,
          fontSize: 12.5,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: 'Archivo',
          fontWeight: FontWeight.w800,
          color: AppColors.lightText,
          fontSize: 12.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        side: const BorderSide(color: AppColors.lightText, width: 1.5),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.lightText,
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
