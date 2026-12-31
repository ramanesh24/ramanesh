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

  static const light = SafetyColors(
    safe: Color(0xFF15803D),
    safeContainer: Color(0xFFDCFCE7),
    medium: Color(0xFFB45309),
    mediumContainer: Color(0xFFFEF3C7),
    high: Color(0xFFC2410C),
    highContainer: Color(0xFFFFEDD5),
    critical: Color(0xFFB91C1C),
    criticalContainer: Color(0xFFFEE2E2),
    subtleBorder: Color(0xFFDDE5E3),
  );

  static const dark = SafetyColors(
    safe: Color(0xFF4ADE80),
    safeContainer: Color(0xFF14532D),
    medium: Color(0xFFFBBF24),
    mediumContainer: Color(0xFF451A03),
    high: Color(0xFFFB923C),
    highContainer: Color(0xFF431407),
    critical: Color(0xFFF87171),
    criticalContainer: Color(0xFF450A0A),
    subtleBorder: Color(0xFF283534),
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
    );
  }
}

extension SafetyThemeContext on BuildContext {
  SafetyColors get safetyColors =>
      Theme.of(this).extension<SafetyColors>() ?? SafetyColors.light;
}

abstract final class AppTheme {
  static const primarySeed = Color(0xFF0F766E);
  static const secondaryAccent = Color(0xFFD97706);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: primarySeed,
      secondary: secondaryAccent,
      brightness: Brightness.light,
      surface: const Color(0xFFF4F7F6),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF4F7F6),
      extensions: const [SafetyColors.light],
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF4F7F6),
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: Color(0xFFDDE5E3)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD2DCDA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD2DCDA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 70,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: primarySeed,
      secondary: secondaryAccent,
      brightness: Brightness.dark,
      surface: const Color(0xFF0E1514),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0E1514),
      extensions: const [SafetyColors.dark],
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF0E1514),
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: Color(0xFF172120),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: Color(0xFF283534)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF172120),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2D3C3A)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2D3C3A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF141D1C),
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 70,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
