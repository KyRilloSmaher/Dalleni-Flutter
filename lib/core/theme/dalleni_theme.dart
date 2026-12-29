import 'package:dalleni/core/widgets/animations.dart';
// ignore_for_file: unused_field, deprecated_member_use

import 'package:flutter/material.dart';

class DalleniTheme {
  DalleniTheme._();

  static const String englishFontFamily = 'Cairo';
  static const String arabicFontFamily = 'PlaypenSansArabic';
  static const String fallbackFontFamily = 'Cairo';

  static const _darkPrimary = Color(0xFF8EC5FF);
  static const _darkPrimaryDim = Color(0xFF6AAAF0);
  static const _darkPrimaryContainer = Color(0xFF7DB8FA);
  static const _darkPrimaryFixed = Color(0xFF7DB8FA);
  static const _darkPrimaryFixedDim = Color(0xFF6AAAF0);
  static const _darkOnPrimary = Color(0xFF00315F);
  static const _darkOnPrimaryContainer = Color(0xFF002A52);
  static const _darkOnPrimaryFixed = Color(0xFF001F3F);
  static const _darkOnPrimaryFixedVariant = Color(0xFF0A467F);
  static const _darkInversePrimary = Color(0xFF0B4F96);
  static const _darkSurfaceTint = Color(0xFF8EC5FF);
  static const _darkTertiary = Color(0xFF6FD3B2);
  static const _darkTertiaryDim = Color(0xFF6FD3B2);
  static const _darkTertiaryContainer = Color(0xFF3FB391);
  static const _darkTertiaryFixed = Color(0xFF97E3CB);
  static const _darkTertiaryFixedDim = Color(0xFF7FD9BC);
  static const _darkOnTertiary = Color(0xFF00382A);
  static const _darkOnTertiaryContainer = Color(0xFF00150F);
  static const _darkOnTertiaryFixed = Color(0xFF00281D);
  static const _darkOnTertiaryFixedVariant = Color(0xFF0F6B54);
  static const _darkBackground = Color(0xFF0A1020);
  static const _darkSurface = Color(0xFF0A1020);
  static const _darkSurfaceDim = Color(0xFF0A1020);
  static const _darkSurfaceBright = Color(0xFF27355A);
  static const _darkSurfaceContainerLowest = Color(0xFF050914);
  static const _darkSurfaceContainerLow = Color(0xFF0F172B);
  static const _darkSurfaceContainer = Color(0xFF141D35);
  static const _darkSurfaceContainerHigh = Color(0xFF1A2542);
  static const _darkSurfaceContainerHighest = Color(0xFF222E50);
  static const _darkSurfaceVariant = Color(0xFF222E50);
  static const _darkInverseSurface = Color(0xFFF9F9F9);
  static const _darkOnBackground = Color(0xFFFFFFFF);
  static const _darkOnSurface = Color(0xFFFFFFFF);
  static const _darkOnSurfaceVariant = Color(0xFFAEB9D4);
  static const _darkInverseOnSurface = Color(0xFF555555);
  static const _darkOutline = Color(0xFF757575);
  static const _darkOutlineVariant = Color(0xFF34446B);
  static const _darkSecondary = Color(0xFFE2E2E2);
  static const _darkSecondaryDim = Color(0xFFD4D4D4);
  static const _darkSecondaryContainer = Color(0xFF454747);
  static const _darkSecondaryFixed = Color(0xFFE2E2E2);
  static const _darkSecondaryFixedDim = Color(0xFFD4D4D4);
  static const _darkOnSecondary = Color(0xFF505252);
  static const _darkOnSecondaryContainer = Color(0xFFD0D0D0);
  static const _darkOnSecondaryFixed = Color(0xFF3E4040);
  static const _darkOnSecondaryFixedVariant = Color(0xFF5A5C5C);
  static const _darkError = Color(0xFFFF7351);
  static const _darkErrorDim = Color(0xFFD53D18);
  static const _darkErrorContainer = Color(0xFFB92902);
  static const _darkOnError = Color(0xFF450900);
  static const _darkOnErrorContainer = Color(0xFFFFD2C8);
  static const _lightPrimary = Color(0xFF0B4F96);
  static const _lightPrimaryDim = Color(0xFF3373B8);
  static const _lightPrimaryContainer = Color(0xFFD6E6FA);
  static const _lightPrimaryFixed = Color(0xFFB9D5F5);
  static const _lightPrimaryFixedDim = Color(0xFF8FBDEB);
  static const _lightOnPrimary = Color(0xFFFFFFFF);
  static const _lightOnPrimaryContainer = Color(0xFF062B54);
  static const _lightOnPrimaryFixed = Color(0xFF062B54);
  static const _lightOnPrimaryFixedVariant = Color(0xFF0A467F);
  static const _lightInversePrimary = Color(0xFFD6E6FA);
  static const _lightSurfaceTint = Color(0xFF0B4F96);
  static const _lightTertiary = Color(0xFF0F6B54);
  static const _lightTertiaryDim = Color(0xFF2E9B7D);
  static const _lightTertiaryContainer = Color(0xFFCDEEE2);
  static const _lightTertiaryFixed = Color(0xFF9BD9C4);
  static const _lightTertiaryFixedDim = Color(0xFF6CC5A9);
  static const _lightOnTertiary = Color(0xFFFFFFFF);
  static const _lightOnTertiaryContainer = Color(0xFF032B20);
  static const _lightOnTertiaryFixed = Color(0xFF032B20);
  static const _lightOnTertiaryFixedVariant = Color(0xFF0F6B54);
  static const _lightBackground = Color(0xFFF1F5FD);
  static const _lightSurface = Color(0xFFF8FAFF);
  static const _lightSurfaceDim = Color(0xFFDCE5F5);
  static const _lightSurfaceBright = Color(0xFFFFFFFF);
  static const _lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const _lightSurfaceContainerLow = Color(0xFFEEF3FD);
  static const _lightSurfaceContainer = Color(0xFFE7EEFB);
  static const _lightSurfaceContainerHigh = Color(0xFFE0E9F9);
  static const _lightSurfaceContainerHighest = Color(0xFFD5E1F6);
  static const _lightSurfaceVariant = Color(0xFFD9E3F5);
  static const _lightInverseSurface = Color(0xFF2C2C2C);
  static const _lightOnBackground = Color(0xFF1A1A1A);
  static const _lightOnSurface = Color(0xFF1A1A1A);
  static const _lightOnSurfaceVariant = Color(0xFF555555);
  static const _lightInverseOnSurface = Color(0xFFF5F5F5);
  static const _lightOutline = Color(0xFF8A8A8A);
  static const _lightOutlineVariant = Color(0xFFCBD8F0);
  static const _lightSecondary = Color(0xFF505252);
  static const _lightSecondaryDim = Color(0xFF6E7070);
  static const _lightSecondaryContainer = Color(0xFFE2E2E2);
  static const _lightSecondaryFixed = Color(0xFFE2E2E2);
  static const _lightSecondaryFixedDim = Color(0xFFD4D4D4);
  static const _lightOnSecondary = Color(0xFFFFFFFF);
  static const _lightOnSecondaryContainer = Color(0xFF2A2B2B);
  static const _lightOnSecondaryFixed = Color(0xFF2A2B2B);
  static const _lightOnSecondaryFixedVariant = Color(0xFF5A5C5C);
  static const _lightError = Color(0xFFBA1A1A);
  static const _lightErrorDim = Color(0xFFD53D18);
  static const _lightErrorContainer = Color(0xFFFFDAD6);
  static const _lightOnError = Color(0xFFFFFFFF);
  static const _lightOnErrorContainer = Color(0xFF410002);

  static ThemeData darkTheme(Locale locale) => _buildTheme(
    locale: locale,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: _darkOnPrimary,
      primaryContainer: _darkPrimaryContainer,
      onPrimaryContainer: _darkOnPrimaryContainer,
      secondary: _darkSecondary,
      onSecondary: _darkOnSecondary,
      secondaryContainer: _darkSecondaryContainer,
      onSecondaryContainer: _darkOnSecondaryContainer,
      tertiary: _darkTertiary,
      onTertiary: _darkOnTertiary,
      tertiaryContainer: _darkTertiaryContainer,
      onTertiaryContainer: _darkOnTertiaryContainer,
      error: _darkError,
      onError: _darkOnError,
      errorContainer: _darkErrorContainer,
      onErrorContainer: _darkOnErrorContainer,
      surface: _darkSurface,
      onSurface: _darkOnSurface,
      surfaceContainerHighest: _darkSurfaceContainerHighest,
      surfaceVariant: _darkSurfaceVariant,
      onSurfaceVariant: _darkOnSurfaceVariant,
      outline: _darkOutline,
      outlineVariant: _darkOutlineVariant,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: _darkInverseSurface,
      onInverseSurface: _darkInverseOnSurface,
      inversePrimary: _darkInversePrimary,
    ),
    scaffoldBackgroundColor: _darkBackground,
    cardColor: _darkSurfaceContainerLow,
    inputFillColor: _darkSurfaceContainerHigh,
  );

  static ThemeData lightTheme(Locale locale) => _buildTheme(
    locale: locale,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: _lightPrimary,
      onPrimary: _lightOnPrimary,
      primaryContainer: _lightPrimaryContainer,
      onPrimaryContainer: _lightOnPrimaryContainer,
      secondary: _lightSecondary,
      onSecondary: _lightOnSecondary,
      secondaryContainer: _lightSecondaryContainer,
      onSecondaryContainer: _lightOnSecondaryContainer,
      tertiary: _lightTertiary,
      onTertiary: _lightOnTertiary,
      tertiaryContainer: _lightTertiaryContainer,
      onTertiaryContainer: _lightOnTertiaryContainer,
      error: _lightError,
      onError: _lightOnError,
      errorContainer: _lightErrorContainer,
      onErrorContainer: _lightOnErrorContainer,
      surface: _lightSurface,
      onSurface: _lightOnSurface,
      surfaceContainerHighest: _lightSurfaceContainerHighest,
      surfaceVariant: _lightSurfaceVariant,
      onSurfaceVariant: _lightOnSurfaceVariant,
      outline: _lightOutline,
      outlineVariant: _lightOutlineVariant,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: _lightInverseSurface,
      onInverseSurface: _lightInverseOnSurface,
      inversePrimary: _lightInversePrimary,
    ),
    scaffoldBackgroundColor: _lightBackground,
    cardColor: _lightSurfaceContainerLowest,
    inputFillColor: _lightSurfaceContainer,
  );

  static ThemeData _buildTheme({
    required Locale locale,
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required Color cardColor,
    required Color inputFillColor,
  }) {
    final fontFamily = locale.languageCode == 'ar'
        ? arabicFontFamily
        : englishFontFamily;

    return ThemeData(
      brightness: colorScheme.brightness,
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      fontFamily: fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: cardColor,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 6,
        shadowColor: _glow(colorScheme),
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 6,
          shadowColor: _glow(colorScheme),
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          minimumSize: const Size.fromHeight(56),
          side: BorderSide(color: colorScheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textTheme: _createTextTheme(
        displayColor: colorScheme.onSurface,
        bodyColor: colorScheme.onSurfaceVariant,
        labelColor: colorScheme.onSurfaceVariant,
        fontFamily: fontFamily,
      ),
      dividerColor: colorScheme.outlineVariant,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SlideFadeTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 5,
          shadowColor: _glow(colorScheme),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            color: colorScheme.onSurface,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: const ChipThemeData(shape: StadiumBorder()),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        indicatorColor: colorScheme.primary,
      ),
    );
  }

  static Color _glow(ColorScheme scheme) => scheme.primary.withValues(
    alpha: scheme.brightness == Brightness.dark ? 0.7 : 0.35,
  );

  static TextTheme _createTextTheme({
    required Color displayColor,
    required Color bodyColor,
    required Color labelColor,
    required String fontFamily,
  }) {
    return TextTheme(
      displayLarge: TextStyle(color: displayColor, fontFamily: fontFamily),
      displayMedium: TextStyle(color: displayColor, fontFamily: fontFamily),
      displaySmall: TextStyle(color: displayColor, fontFamily: fontFamily),
      headlineLarge: TextStyle(color: displayColor, fontFamily: fontFamily),
      headlineMedium: TextStyle(color: displayColor, fontFamily: fontFamily),
      headlineSmall: TextStyle(color: displayColor, fontFamily: fontFamily),
      titleLarge: TextStyle(color: displayColor, fontFamily: fontFamily),
      titleMedium: TextStyle(color: displayColor, fontFamily: fontFamily),
      titleSmall: TextStyle(color: displayColor, fontFamily: fontFamily),
      bodyLarge: TextStyle(color: bodyColor, fontFamily: fontFamily),
      bodyMedium: TextStyle(color: bodyColor, fontFamily: fontFamily),
      bodySmall: TextStyle(color: bodyColor, fontFamily: fontFamily),
      labelLarge: TextStyle(color: labelColor, fontFamily: fontFamily),
      labelMedium: TextStyle(color: labelColor, fontFamily: fontFamily),
      labelSmall: TextStyle(color: labelColor, fontFamily: fontFamily),
    );
  }
}

extension DalleniColorsExtension on BuildContext {
  DalleniColors get dalleniColors {
    final brightness = Theme.of(this).brightness;
    return brightness == Brightness.dark
        ? DalleniColors.dark
        : DalleniColors.light;
  }
}

class DalleniColors {
  const DalleniColors({
    required this.primary,
    required this.primaryDim,
    required this.primaryContainer,
    required this.primaryFixed,
    required this.primaryFixedDim,
    required this.onPrimary,
    required this.onPrimaryContainer,
    required this.onPrimaryFixed,
    required this.onPrimaryFixedVariant,
    required this.inversePrimary,
    required this.surfaceTint,
    required this.tertiary,
    required this.tertiaryDim,
    required this.tertiaryContainer,
    required this.tertiaryFixed,
    required this.tertiaryFixedDim,
    required this.onTertiary,
    required this.onTertiaryContainer,
    required this.onTertiaryFixed,
    required this.onTertiaryFixedVariant,
    required this.background,
    required this.surface,
    required this.surfaceDim,
    required this.surfaceBright,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.surfaceVariant,
    required this.inverseSurface,
    required this.onBackground,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.inverseOnSurface,
    required this.outline,
    required this.outlineVariant,
    required this.secondary,
    required this.secondaryDim,
    required this.secondaryContainer,
    required this.secondaryFixed,
    required this.secondaryFixedDim,
    required this.onSecondary,
    required this.onSecondaryContainer,
    required this.onSecondaryFixed,
    required this.onSecondaryFixedVariant,
    required this.error,
    required this.errorDim,
    required this.errorContainer,
    required this.onError,
    required this.onErrorContainer,
    required this.primaryGlow,
    required this.tertiaryGlow,
    required this.backgroundappbar,
  });

  final Color primary;
  final Color primaryDim;
  final Color primaryContainer;
  final Color primaryFixed;
  final Color primaryFixedDim;
  final Color onPrimary;
  final Color onPrimaryContainer;
  final Color onPrimaryFixed;
  final Color onPrimaryFixedVariant;
  final Color inversePrimary;
  final Color surfaceTint;
  final Color tertiary;
  final Color tertiaryDim;
  final Color tertiaryContainer;
  final Color tertiaryFixed;
  final Color tertiaryFixedDim;
  final Color onTertiary;
  final Color onTertiaryContainer;
  final Color onTertiaryFixed;
  final Color onTertiaryFixedVariant;
  final Color background;
  final Color surface;
  final Color surfaceDim;
  final Color surfaceBright;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color surfaceVariant;
  final Color inverseSurface;
  final Color onBackground;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color inverseOnSurface;
  final Color outline;
  final Color outlineVariant;
  final Color secondary;
  final Color secondaryDim;
  final Color secondaryContainer;
  final Color secondaryFixed;
  final Color secondaryFixedDim;
  final Color onSecondary;
  final Color onSecondaryContainer;
  final Color onSecondaryFixed;
  final Color onSecondaryFixedVariant;
  final Color error;
  final Color errorDim;
  final Color errorContainer;
  final Color onError;
  final Color onErrorContainer;
  final Color primaryGlow;
  final Color tertiaryGlow;
  final Color backgroundappbar;
  static const dark = DalleniColors(
    primary: Color(0xFF8EC5FF),
    primaryDim: Color(0xFF6AAAF0),
    primaryContainer: Color(0xFF7DB8FA),
    primaryFixed: Color(0xFF7DB8FA),
    primaryFixedDim: Color(0xFF6AAAF0),
    onPrimary: Color(0xFF00315F),
    onPrimaryContainer: Color(0xFF002A52),
    onPrimaryFixed: Color(0xFF001F3F),
    onPrimaryFixedVariant: Color(0xFF0A467F),
    inversePrimary: Color(0xFF0B4F96),
    surfaceTint: Color(0xFF8EC5FF),
    tertiary: Color(0xFF6FD3B2),
    tertiaryDim: Color(0xFF6FD3B2),
    tertiaryContainer: Color(0xFF3FB391),
    tertiaryFixed: Color(0xFF97E3CB),
    tertiaryFixedDim: Color(0xFF7FD9BC),
    onTertiary: Color(0xFF00382A),
    onTertiaryContainer: Color(0xFF00150F),
    onTertiaryFixed: Color(0xFF00281D),
    onTertiaryFixedVariant: Color(0xFF0F6B54),
    background: Color(0xFF0E0E0E),
    backgroundappbar: Color(0xFF181818),
    surface: Color(0xFF0E0E0E),
    surfaceDim: Color(0xFF0E0E0E),
    surfaceBright: Color(0xFF2C2C2C),
    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF131313),
    surfaceContainer: Color(0xFF191919),
    surfaceContainerHigh: Color(0xFF1F1F1F),
    surfaceContainerHighest: Color(0xFF262626),
    surfaceVariant: Color(0xFF262626),
    inverseSurface: Color(0xFFF9F9F9),
    onBackground: Color(0xFFFFFFFF),
    onSurface: Color(0xFFFFFFFF),
    onSurfaceVariant: Color(0xFFABABAB),
    inverseOnSurface: Color(0xFF555555),
    outline: Color(0xFF757575),
    outlineVariant: Color(0xFF484848),
    secondary: Color(0xFFE2E2E2),
    secondaryDim: Color(0xFFD4D4D4),
    secondaryContainer: Color(0xFF454747),
    secondaryFixed: Color(0xFFE2E2E2),
    secondaryFixedDim: Color(0xFFD4D4D4),
    onSecondary: Color(0xFF505252),
    onSecondaryContainer: Color(0xFFD0D0D0),
    onSecondaryFixed: Color(0xFF3E4040),
    onSecondaryFixedVariant: Color(0xFF5A5C5C),
    error: Color(0xFFFF7351),
    errorDim: Color(0xFFD53D18),
    errorContainer: Color(0xFFB92902),
    onError: Color(0xFF450900),
    onErrorContainer: Color(0xFFFFD2C8),
    primaryGlow: Color(0x268EC5FF),
    tertiaryGlow: Color(0x1A6FD3B2),
  );

  static const light = DalleniColors(
    primary: Color(0xFF0B4F96),
    primaryDim: Color(0xFF3373B8),
    primaryContainer: Color(0xFFD6E6FA),
    primaryFixed: Color(0xFFB9D5F5),
    primaryFixedDim: Color(0xFF8FBDEB),
    onPrimary: Color(0xFFFFFFFF),
    onPrimaryContainer: Color(0xFF062B54),
    onPrimaryFixed: Color(0xFF062B54),
    onPrimaryFixedVariant: Color(0xFF0A467F),
    inversePrimary: Color(0xFFD6E6FA),
    surfaceTint: Color(0xFF0B4F96),
    tertiary: Color(0xFF0F6B54),
    tertiaryDim: Color(0xFF2E9B7D),
    tertiaryContainer: Color(0xFFCDEEE2),
    tertiaryFixed: Color(0xFF9BD9C4),
    tertiaryFixedDim: Color(0xFF6CC5A9),
    onTertiary: Color(0xFFFFFFFF),
    onTertiaryContainer: Color(0xFF032B20),
    onTertiaryFixed: Color(0xFF032B20),
    onTertiaryFixedVariant: Color(0xFF0F6B54),
    background: Color(0xFFFAFAFA),
    backgroundappbar: Color(0xFFFFFFFF),
    surface: Color(0xFFFAFAFA),
    surfaceDim: Color(0xFFE8E8E8),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F5F5),
    surfaceContainer: Color(0xFFEEEEEE),
    surfaceContainerHigh: Color(0xFFE5E5E5),
    surfaceContainerHighest: Color(0xFFDDDDDD),
    surfaceVariant: Color(0xFFE0E0E0),
    inverseSurface: Color(0xFF2C2C2C),
    onBackground: Color(0xFF1A1A1A),
    onSurface: Color(0xFF1A1A1A),
    onSurfaceVariant: Color(0xFF555555),
    inverseOnSurface: Color(0xFFF5F5F5),
    outline: Color(0xFF8A8A8A),
    outlineVariant: Color(0xFFC0C0C0),
    secondary: Color(0xFF505252),
    secondaryDim: Color(0xFF6E7070),
    secondaryContainer: Color(0xFFE2E2E2),
    secondaryFixed: Color(0xFFE2E2E2),
    secondaryFixedDim: Color(0xFFD4D4D4),
    onSecondary: Color(0xFFFFFFFF),
    onSecondaryContainer: Color(0xFF2A2B2B),
    onSecondaryFixed: Color(0xFF2A2B2B),
    onSecondaryFixedVariant: Color(0xFF5A5C5C),
    error: Color(0xFFBA1A1A),
    errorDim: Color(0xFFD53D18),
    errorContainer: Color(0xFFFFDAD6),
    onError: Color(0xFFFFFFFF),
    onErrorContainer: Color(0xFF410002),
    primaryGlow: Color(0x1A0B4F96),
    tertiaryGlow: Color(0x140F6B54),
  );
}

/// Card surface with the brand's blue shadow (a stronger glow in dark mode).
extension BlueCard on BuildContext {
  BoxDecoration blueCard({double radius = 24}) {
    final dark = Theme.of(this).brightness == Brightness.dark;
    final primary = dalleniColors.primary;
    return BoxDecoration(
      color: Theme.of(this).cardColor,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: primary.withValues(alpha: dark ? 0.28 : 0.10)),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: dark ? 0.35 : 0.20),
          blurRadius: dark ? 24 : 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
