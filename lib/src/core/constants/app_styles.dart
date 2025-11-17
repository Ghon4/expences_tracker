import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Design system constants for spacing, sizing, borders, shadows, and typography
class AppStyles {
  const AppStyles._();

  // ==================== Border Radius ====================
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;
  static const double radiusXXXL = 30.0;

  // Semantic radius names
  static const double radiusCard = radiusSM;
  static const double radiusButton = radiusMD;
  static const double radiusInput = radiusSM;
  static const double radiusChip = radiusXL;
  static const double radiusBadge = radiusXXXL;

  // ==================== Spacing ====================
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 12.0;
  static const double spacingLG = 16.0;
  static const double spacingXL = 20.0;
  static const double spacingXXL = 24.0;
  static const double spacingXXXL = 32.0;
  static const double spacingXXXXL = 40.0;

  // ==================== Sizing ====================
  static const double iconSizeXS = 12.0;
  static const double iconSizeSM = 16.0;
  static const double iconSizeSM2 = 18.0;
  static const double iconSizeMD = 20.0;
  static const double iconSizeLG = 24.0;
  static const double iconSizeXL = 32.0;
  static const double iconSizeXXL = 40.0;
  static const double iconSizeXXXL = 48.0;

  static const double buttonHeightSM = 36.0;
  static const double buttonHeightMD = 44.0;
  static const double buttonHeightLG = 52.0;

  // Layout-specific sizes
  static const double avatarSize = 48.0;
  static const double fabSize = 64.0;
  static const double navBarHeight = 100.0;
  static const double decorativeCircleLarge = 130.0;
  static const double decorativeCircleMedium = 100.0;
  static const double decorativeCircleSmall = 60.0;
  static const double categoryIconSize = 52.0;
  static const double categoryGridIconSize = 56.0;

  // Dashboard-specific sizes
  static const double headerHeightExpanded = 300.0;
  static const double headerHeightCollapsed = 200.0;
  static const double totalsCardTopOffset = 140.0;

  // Loading indicator sizes
  static const double loadingIndicatorSmall = 20.0;
  static const double loadingIndicatorStrokeWidth = 2.0;

  // Grid configuration
  static const int categoryGridColumns = 4;
  static const double categoryGridAspectRatio = 0.85;

  // Scroll thresholds
  static const double scrollLoadMoreThreshold = 200.0;

  // Image quality
  static const int imageQuality = 85;

  // ==================== Shadows ====================
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get floatingShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.15),
      blurRadius: 20,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get fabShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.2),
      blurRadius: 16,
      offset: const Offset(0, 4),
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> get subtleShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 6,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.12),
      blurRadius: 24,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];

  // ==================== Padding ====================
  static const EdgeInsets paddingXS = EdgeInsets.all(spacingXS);
  static const EdgeInsets paddingSM = EdgeInsets.all(spacingSM);
  static const EdgeInsets paddingMD = EdgeInsets.all(spacingMD);
  static const EdgeInsets paddingLG = EdgeInsets.all(spacingLG);
  static const EdgeInsets paddingXL = EdgeInsets.all(spacingXL);
  static const EdgeInsets paddingXXL = EdgeInsets.all(spacingXXL);

  static const EdgeInsets paddingCard = EdgeInsets.all(spacingXL);
  static const EdgeInsets paddingInput = EdgeInsets.symmetric(
    horizontal: spacingLG,
    vertical: spacingLG,
  );
  static const EdgeInsets paddingButton = EdgeInsets.symmetric(
    horizontal: spacingLG,
    vertical: spacingMD,
  );
  static const EdgeInsets paddingSection = EdgeInsets.all(spacingLG);
  static const EdgeInsets paddingScreen = EdgeInsets.all(spacingLG);

  // ==================== Borders ====================
  static const BorderSide borderDefault = BorderSide(
    color: Color(0xFFE2E8F0),
    width: 1.0,
  );

  static const BorderSide borderFocused = BorderSide(
    color: AppColors.primary,
    width: 2.0,
  );

  static const BorderSide borderError = BorderSide(
    color: AppColors.danger,
    width: 1.0,
  );

  // ==================== Durations ====================
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);

  // ==================== Curves ====================
  static const Curve curveDefault = Curves.easeInOut;
  static const Curve curveEaseOut = Curves.easeOut;
  static const Curve curveEaseIn = Curves.easeIn;
}
