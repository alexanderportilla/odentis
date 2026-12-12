// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'odentis_colors.dart';

ThemeData buildOdentisTheme() {
  const colorScheme = ColorScheme.light(
    primary: OdentisColors.tealPrimary,
    onPrimary: Colors.white,
    primaryContainer: OdentisColors.tealContainer,
    onPrimaryContainer: OdentisColors.onTealContainer,
    secondary: OdentisColors.mintSecondary,
    onSecondary: Colors.white,
    secondaryContainer: OdentisColors.mintContainer,
    onSecondaryContainer: OdentisColors.onMintContainer,
    tertiary: OdentisColors.slateTertiary,
    onTertiary: Colors.white,
    tertiaryContainer: OdentisColors.slateTertiaryContainer,
    surface: OdentisColors.pureWhiteSurface,
    onSurface: OdentisColors.deepSlateText,
    surfaceContainerHighest: OdentisColors.softSurfaceVariant,
    onSurfaceVariant: OdentisColors.mutedSlateText,
    outline: OdentisColors.subtleOutline,
    outlineVariant: OdentisColors.subtleOutline,
    error: OdentisColors.roseAlert,
    onError: Colors.white,
    errorContainer: OdentisColors.roseSoft,
  );

  const textTheme = TextTheme(
    headlineLarge: TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 28,
      height: 34 / 28,
      letterSpacing: -0.5,
      color: OdentisColors.deepSlateText,
    ),
    headlineMedium: TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 22,
      height: 28 / 22,
      letterSpacing: -0.25,
      color: OdentisColors.deepSlateText,
    ),
    titleLarge: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 18,
      height: 24 / 18,
      color: OdentisColors.deepSlateText,
    ),
    titleMedium: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 16,
      height: 22 / 16,
      color: OdentisColors.deepSlateText,
    ),
    bodyLarge: TextStyle(
      fontWeight: FontWeight.normal,
      fontSize: 15,
      height: 22 / 15,
      color: OdentisColors.deepSlateText,
    ),
    bodyMedium: TextStyle(
      fontWeight: FontWeight.normal,
      fontSize: 14,
      height: 20 / 14,
      color: OdentisColors.deepSlateText,
    ),
    labelLarge: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 13,
      height: 18 / 13,
      color: OdentisColors.deepSlateText,
    ),
    labelMedium: TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 12,
      height: 16 / 12,
      color: OdentisColors.deepSlateText,
    ),
    labelSmall: TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 14 / 11,
      color: OdentisColors.deepSlateText,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: OdentisColors.porcelainBackground,
    textTheme: textTheme,
    cardTheme: CardThemeData(
      color: OdentisColors.pureWhiteSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: OdentisColors.subtleOutline),
      ),
    ),
  );
}
