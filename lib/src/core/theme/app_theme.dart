import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../design_system/typography.dart';

/// Builds the app theme using the design system
ThemeData buildAppTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    useMaterial3: true,
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,

    // Text Theme using design system typography
    textTheme: TextTheme(
      displayLarge: AppTypography.displayLarge,
      displayMedium: AppTypography.displayMedium,
      displaySmall: AppTypography.displaySmall,
      headlineLarge: AppTypography.headlineLarge,
      headlineMedium: AppTypography.headlineMedium,
      headlineSmall: AppTypography.headlineSmall,
      titleLarge: AppTypography.titleLarge,
      titleMedium: AppTypography.titleMedium,
      titleSmall: AppTypography.titleSmall,
      bodyLarge: AppTypography.bodyLarge,
      bodyMedium: AppTypography.bodyMedium,
      bodySmall: AppTypography.bodySmall,
      labelLarge: AppTypography.labelLarge,
      labelMedium: AppTypography.labelMedium,
      labelSmall: AppTypography.labelSmall,
    ),

    // AppBar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: AppTypography.headlineLarge,
      iconTheme: const IconThemeData(
        color: AppColors.textPrimary,
        size: AppStyles.iconSizeLG,
      ),
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputFieldBackground,
      contentPadding: AppStyles.paddingInput,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusInput),
        borderSide: AppStyles.borderDefault,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusInput),
        borderSide: AppStyles.borderDefault,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusInput),
        borderSide: AppStyles.borderFocused,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusInput),
        borderSide: AppStyles.borderError,
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusInput),
        borderSide: AppStyles.borderError,
      ),
      labelStyle: AppTypography.bodyMedium,
      hintStyle: AppTypography.bodyMediumSecondary,
    ),

    // Card Theme
    cardTheme: CardThemeData(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusCard),
      ),
      elevation: 0,
      margin: EdgeInsets.zero,
      shadowColor: AppColors.shadowColor,
    ),

    // Button Themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: AppStyles.paddingButton,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusButton),
        ),
        textStyle: AppTypography.buttonText,
        elevation: 0,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: AppStyles.paddingButton,
        textStyle: AppTypography.buttonTextSecondary,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: AppStyles.paddingButton,
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusButton),
        ),
        textStyle: AppTypography.buttonTextSecondary,
      ),
    ),

    // Floating Action Button Theme
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
      elevation: 4,
    ),

    // Navigation Bar Theme
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: AppColors.primary,
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      iconTheme: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const IconThemeData(
            color: AppColors.primary,
            size: AppStyles.iconSizeLG,
          );
        }
        return const IconThemeData(
          color: AppColors.textSecondary,
          size: AppStyles.iconSizeLG,
        );
      }),
      labelTextStyle: const MaterialStatePropertyAll(AppTypography.labelSmall),
    ),

    // Chip Theme
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.inputFieldBackground,
      selectedColor: AppColors.primary,
      labelStyle: AppTypography.labelMedium,
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyles.spacingMD,
        vertical: AppStyles.spacingSM,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusChip),
      ),
    ),

    // Divider Theme
    dividerTheme: const DividerThemeData(
      color: Color(0xFFE2E8F0),
      thickness: 1,
      space: 1,
    ),
  );
}
