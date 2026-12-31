import 'package:material_ui/material_ui.dart';

class SafetyColors extends ThemeExtension<SafetyColors> {
  const SafetyColors({
    required this.safe,
    required this.safeContainer,
    required this.medium,
    required this.mediumContainer,
    required this.high,
    required this.highContainer,
    required this.critical,
    required this.criticalContainer,
    required this.subtleBorder,
    required this.heroStart,
    required this.heroMiddle,
    required this.heroEnd,
    required this.heroShadow,
    required this.infoAccent,
  });

  final Color safe;
  final Color safeContainer;
  final Color medium;
  final Color mediumContainer;
  final Color high;
  final Color highContainer;
  final Color critical;
  final Color criticalContainer;
  final Color subtleBorder;
  final Color heroStart;
  final Color heroMiddle;
  final Color heroEnd;
  final Color heroShadow;
  final Color infoAccent;

  static const light = SafetyColors(
    safe: Color(0xFF059669),
    safeContainer: Color(0xFFECFDF5),
    medium: Color(0xFFD97706),
    mediumContainer: Color(0xFFFFFBEB),
    high: Color(0xFFEA580C),
    highContainer: Color(0xFFFFF7ED),
    critical: Color(0xFFDC2626),
    criticalContainer: Color(0xFFFEF2F2),
    subtleBorder: Color(0xFFDCE5F2),
    heroStart: Color(0xFF1E3A8A),
    heroMiddle: Color(0xFF1D4ED8),
    heroEnd: Color(0xFF0284C7),
    heroShadow: Color(0x2E1D4ED8),
    infoAccent: Color(0xFF0284C7),
  );

  static const dark = SafetyColors(
    safe: Color(0xFF34D399),
    safeContainer: Color(0xFF064E3B),
    medium: Color(0xFFFBBF24),
    mediumContainer: Color(0xFF451A03),
    high: Color(0xFFFB923C),
    highContainer: Color(0xFF431407),
    critical: Color(0xFFF87171),
    criticalContainer: Color(0xFF450A0A),
    subtleBorder: Color(0xFF22324F),
    heroStart: Color(0xFF172554),
    heroMiddle: Color(0xFF1E40AF),
    heroEnd: Color(0xFF0369A1),
    heroShadow: Color(0x40000000),
    infoAccent: Color(0xFF38BDF8),
  );

  @override
  SafetyColors copyWith({
    Color? safe,
    Color? safeContainer,
    Color? medium,
    Color? mediumContainer,
    Color? high,
    Color? highContainer,
    Color? critical,
    Color? criticalContainer,
    Color? subtleBorder,
    Color? heroStart,
    Color? heroMiddle,
    Color? heroEnd,
    Color? heroShadow,
    Color? infoAccent,
  }) {
    return SafetyColors(
      safe: safe ?? this.safe,
      safeContainer: safeContainer ?? this.safeContainer,
      medium: medium ?? this.medium,
      mediumContainer: mediumContainer ?? this.mediumContainer,
      high: high ?? this.high,
      highContainer: highContainer ?? this.highContainer,
      critical: critical ?? this.critical,
      criticalContainer: criticalContainer ?? this.criticalContainer,
      subtleBorder: subtleBorder ?? this.subtleBorder,
      heroStart: heroStart ?? this.heroStart,
      heroMiddle: heroMiddle ?? this.heroMiddle,
      heroEnd: heroEnd ?? this.heroEnd,
      heroShadow: heroShadow ?? this.heroShadow,
      infoAccent: infoAccent ?? this.infoAccent,
    );
  }

  @override
  SafetyColors lerp(covariant ThemeExtension<SafetyColors>? other, double t) {
    if (other is! SafetyColors) return this;
    return SafetyColors(
      safe: Color.lerp(safe, other.safe, t)!,
      safeContainer: Color.lerp(safeContainer, other.safeContainer, t)!,
      medium: Color.lerp(medium, other.medium, t)!,
      mediumContainer: Color.lerp(mediumContainer, other.mediumContainer, t)!,
      high: Color.lerp(high, other.high, t)!,
      highContainer: Color.lerp(highContainer, other.highContainer, t)!,
      critical: Color.lerp(critical, other.critical, t)!,
      criticalContainer: Color.lerp(
        criticalContainer,
        other.criticalContainer,
        t,
      )!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroMiddle: Color.lerp(heroMiddle, other.heroMiddle, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      heroShadow: Color.lerp(heroShadow, other.heroShadow, t)!,
      infoAccent: Color.lerp(infoAccent, other.infoAccent, t)!,
    );
  }
}

extension SafetyThemeContext on BuildContext {
  SafetyColors get safetyColors =>
      Theme.of(this).extension<SafetyColors>() ?? SafetyColors.light;
}

abstract final class AppTheme {
  static const primaryBlue = Color(0xFF1D4ED8);
  static const secondarySky = Color(0xFF0284C7);

  static TextTheme _buildTextTheme(Color ink, Color mutedInk) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.18,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.45,
        height: 1.22,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        height: 1.25,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
        height: 1.3,
        color: ink,
      ),
      titleSmall: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.05,
        height: 1.3,
        color: ink,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: ink,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.42,
        color: ink,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.38,
        color: mutedInk,
      ),
      labelLarge: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: ink,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
        color: ink,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: mutedInk,
      ),
    );
  }

  static ThemeData get light {
    const canvas = Color(0xFFF4F7FC);
    const white = Color(0xFFFFFFFF);
    const border = Color(0xFFDCE5F2);
    const ink = Color(0xFF0F172A);
    const mutedInk = Color(0xFF475569);

    final scheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.light,
    ).copyWith(
      primary: primaryBlue,
      onPrimary: white,
      primaryContainer: const Color(0xFFDBEAFE),
      onPrimaryContainer: const Color(0xFF1E3A8A),
      secondary: secondarySky,
      onSecondary: white,
      secondaryContainer: const Color(0xFFE0F2FE),
      onSecondaryContainer: const Color(0xFF0C4A6E),
      surface: canvas,
      onSurface: ink,
      onSurfaceVariant: mutedInk,
      surfaceContainerLowest: white,
      surfaceContainerLow: const Color(0xFFF8FAFE),
      surfaceContainer: const Color(0xFFEDF2FA),
      surfaceContainerHigh: const Color(0xFFE4ECF7),
      surfaceContainerHighest: const Color(0xFFDCE6F4),
      outline: const Color(0xFFB6C5DB),
      outlineVariant: border,
    );

    final textTheme = _buildTextTheme(ink, mutedInk);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: canvas,
      extensions: const [SafetyColors.light],
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: white,
        shadowColor: Color(0x141E3A8A),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
          side: BorderSide(color: border),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: const TextStyle(
          color: Color(0xFF64748B),
          fontWeight: FontWeight.w400,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryBlue, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: primaryBlue,
          side: const BorderSide(color: Color(0xFFBFDBFE), width: 1.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryBlue,
        foregroundColor: white,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF1F5FB),
        selectedColor: const Color(0xFFDBEAFE),
        side: const BorderSide(color: border),
        checkmarkColor: primaryBlue,
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E3A8A),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryBlue,
        inactiveTrackColor: const Color(0xFFDBEAFE),
        thumbColor: primaryBlue,
        overlayColor: primaryBlue.withValues(alpha: 0.14),
        valueIndicatorColor: primaryBlue,
        valueIndicatorTextStyle: const TextStyle(
          color: white,
          fontWeight: FontWeight.w700,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: white,
        indicatorColor: const Color(0xFFDBEAFE),
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primaryBlue, size: 24);
          }
          return const IconThemeData(color: Color(0xFF64748B), size: 23);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: primaryBlue,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: const TextStyle(
          color: white,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static ThemeData get dark {
    const canvas = Color(0xFF0B1220);
    const cardColor = Color(0xFF111B2E);
    const border = Color(0xFF22324F);
    const ink = Color(0xFFF1F5F9);
    const mutedInk = Color(0xFF94A3B8);
    const brightBlue = Color(0xFF60A5FA);

    final scheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.dark,
    ).copyWith(
      primary: brightBlue,
      onPrimary: const Color(0xFF0B1220),
      primaryContainer: const Color(0xFF1E3A8A),
      onPrimaryContainer: const Color(0xFFDBEAFE),
      secondary: const Color(0xFF38BDF8),
      onSecondary: const Color(0xFF0B1220),
      secondaryContainer: const Color(0xFF0C4A6E),
      onSecondaryContainer: const Color(0xFFE0F2FE),
      surface: canvas,
      onSurface: ink,
      onSurfaceVariant: mutedInk,
      surfaceContainerLowest: const Color(0xFF090F1A),
      surfaceContainerLow: const Color(0xFF0F182A),
      surfaceContainer: cardColor,
      surfaceContainerHigh: const Color(0xFF18253E),
      surfaceContainerHighest: const Color(0xFF21314F),
      outline: const Color(0xFF334768),
      outlineVariant: border,
    );

    final textTheme = _buildTextTheme(ink, mutedInk);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: canvas,
      extensions: const [SafetyColors.dark],
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: cardColor,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
          side: BorderSide(color: border),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: const TextStyle(color: mutedInk),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: brightBlue, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: brightBlue,
          side: const BorderSide(color: Color(0xFF2E4975), width: 1.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF16233A),
        selectedColor: const Color(0xFF1E3A8A),
        side: const BorderSide(color: border),
        checkmarkColor: brightBlue,
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFFDBEAFE),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: brightBlue,
        inactiveTrackColor: const Color(0xFF1E3A8A),
        thumbColor: brightBlue,
        overlayColor: brightBlue.withValues(alpha: 0.18),
        valueIndicatorColor: const Color(0xFF2563EB),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0F182A),
        indicatorColor: const Color(0xFF1E3A8A),
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: brightBlue, size: 24);
          }
          return const IconThemeData(color: mutedInk, size: 23);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: brightBlue,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: mutedInk,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1E293B),
        contentTextStyle: const TextStyle(color: ink),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
