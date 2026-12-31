import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const royalBlue = Color(0xFF2457C5);
  static const blue = royalBlue;
  static const royalBlueLight = Color(0xFF3E70DC);
  static const deepBlue = Color(0xFF142B57);
  static const navy = deepBlue;
  static const silver = Color(0xFFC8D0DC);
  static const silverLight = Color(0xFFE8ECF2);
  static const silverMist = Color(0xFFF1F4F8);
  static const steel = Color(0xFF65748B);
  static const muted = steel;
  static const background = Color(0xFFF4F6FA);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFDCE2EB);
  static const success = Color(0xFF2E806A);
  static const successLight = Color(0xFFE6F4EF);
  static const error = Color(0xFFB42318);
}

abstract final class AppGradients {
  static const royalHero = LinearGradient(
    colors: [AppColors.deepBlue, AppColors.royalBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const silverSheen = LinearGradient(
    colors: [AppColors.silverMist, AppColors.silverLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

abstract final class AppShadows {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: AppColors.deepBlue.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get hero => [
        BoxShadow(
          color: AppColors.royalBlue.withValues(alpha: 0.18),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const section = 32.0;
  static const page = 40.0;
}

abstract final class AppIconSizes {
  static const xs = 16.0;
  static const sm = 19.0;
  static const md = 22.0;
  static const lg = 26.0;
  static const xl = 34.0;
  static const xxl = 48.0;
}

abstract final class AppBreakpoints {
  static const compact = 600.0;
  static const medium = 720.0;
  static const expanded = 840.0;
}

abstract final class AppRadius {
  static const control = 12.0;
  static const card = 18.0;
  static const panel = 24.0;
  static const pill = 999.0;
}

abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.royalBlue,
      onPrimary: Colors.white,
      secondary: AppColors.steel,
      onSecondary: Colors.white,
      error: Color(0xFFB42318),
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.deepBlue,
      outline: AppColors.border,
      shadow: AppColors.deepBlue,
      inverseSurface: AppColors.deepBlue,
      onInverseSurface: Colors.white,
      inversePrimary: Color(0xFFB9CBFF),
      surfaceTint: AppColors.royalBlue,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Roboto',
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 36,
          fontWeight: FontWeight.w800,
          height: 1.12,
          letterSpacing: -0.8,
        ),
        displayMedium: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 32,
          fontWeight: FontWeight.w800,
          height: 1.15,
          letterSpacing: -0.5,
        ),
        headlineMedium: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 1.15,
          letterSpacing: -0.3,
        ),
        titleLarge: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        titleMedium: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.35,
        ),
        bodyLarge: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 16,
          height: 1.5,
        ),
        bodyMedium: const TextStyle(
          color: AppColors.steel,
          fontSize: 14,
          height: 1.45,
        ),
        bodySmall: const TextStyle(
          color: AppColors.steel,
          fontSize: 12,
          height: 1.4,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.15,
        ),
        labelMedium: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
        labelSmall: const TextStyle(
          color: AppColors.steel,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.deepBlue,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.deepBlue,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.royalBlue, size: 22),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.royalBlue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.silverLight,
          disabledForegroundColor: AppColors.steel,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.royalBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.royalBlue,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          side: const BorderSide(color: AppColors.silver, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.royalBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.royalBlue, width: 1.6),
        ),
        labelStyle: const TextStyle(color: AppColors.steel),
        hintStyle: const TextStyle(color: AppColors.steel),
        prefixIconColor: AppColors.steel,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.royalBlue,
        secondarySelectedColor: AppColors.royalBlue,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        labelStyle: const TextStyle(color: AppColors.deepBlue),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.royalBlue.withValues(alpha: 0.12),
        elevation: 0,
        height: 76,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? AppColors.royalBlue
                : AppColors.steel,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.royalBlue.withValues(alpha: 0.12),
        selectedIconTheme: const IconThemeData(color: AppColors.royalBlue),
        unselectedIconTheme: const IconThemeData(color: AppColors.steel),
        selectedLabelTextStyle: const TextStyle(
          color: AppColors.royalBlue,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: AppColors.steel,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.silverLight,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
