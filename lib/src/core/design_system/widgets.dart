import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import 'typography.dart';

/// Design system utilities and reusable widgets
class DesignSystem {
  const DesignSystem._();

  // ==================== Helper Methods ====================

  /// Get spacing value by name
  static double spacing(String name) {
    switch (name) {
      case 'xs':
        return AppStyles.spacingXS;
      case 'sm':
        return AppStyles.spacingSM;
      case 'md':
        return AppStyles.spacingMD;
      case 'lg':
        return AppStyles.spacingLG;
      case 'xl':
        return AppStyles.spacingXL;
      case 'xxl':
        return AppStyles.spacingXXL;
      case 'xxxl':
        return AppStyles.spacingXXXL;
      default:
        return AppStyles.spacingLG;
    }
  }

  /// Get radius value by name
  static double radius(String name) {
    switch (name) {
      case 'xs':
        return AppStyles.radiusXS;
      case 'sm':
        return AppStyles.radiusSM;
      case 'md':
        return AppStyles.radiusMD;
      case 'lg':
        return AppStyles.radiusLG;
      case 'xl':
        return AppStyles.radiusXL;
      case 'xxl':
        return AppStyles.radiusXXL;
      case 'xxxl':
        return AppStyles.radiusXXXL;
      default:
        return AppStyles.radiusMD;
    }
  }
}

// ==================== Reusable Widgets ====================

/// Standardized card widget
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.radius,
    this.color,
    this.shadow,
  });

  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;
  final double? radius;
  final Color? color;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? AppStyles.paddingCard,
      margin: margin ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        color: color ?? AppColors.card,
        borderRadius: BorderRadius.circular(radius ?? AppStyles.radiusCard),
        boxShadow: shadow ?? AppStyles.cardShadow,
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius ?? AppStyles.radiusCard),
        child: card,
      );
    }

    return card;
  }
}

/// Standardized button widget
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.width,
    this.icon,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final double? width;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    Color backgroundColor;
    Color foregroundColor;

    switch (variant) {
      case AppButtonVariant.primary:
        backgroundColor = isEnabled ? AppColors.primary : AppColors.disabled;
        foregroundColor = Colors.white;
        break;
      case AppButtonVariant.secondary:
        backgroundColor = isEnabled ? AppColors.card : AppColors.disabled;
        foregroundColor = isEnabled
            ? AppColors.textPrimary
            : AppColors.textSecondary;
        break;
      case AppButtonVariant.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = isEnabled
            ? AppColors.primary
            : AppColors.textSecondary;
        break;
      case AppButtonVariant.text:
        backgroundColor = Colors.transparent;
        foregroundColor = isEnabled
            ? AppColors.primary
            : AppColors.textSecondary;
        break;
    }

    double height;
    EdgeInsets padding;
    double fontSize;

    switch (size) {
      case AppButtonSize.small:
        height = AppStyles.buttonHeightSM;
        padding = const EdgeInsets.symmetric(
          horizontal: AppStyles.spacingLG,
          vertical: AppStyles.spacingSM,
        );
        fontSize = 14;
        break;
      case AppButtonSize.medium:
        height = AppStyles.buttonHeightMD;
        padding = AppStyles.paddingButton;
        fontSize = 16;
        break;
      case AppButtonSize.large:
        height = AppStyles.buttonHeightLG;
        padding = const EdgeInsets.symmetric(
          horizontal: AppStyles.spacingXL,
          vertical: AppStyles.spacingLG,
        );
        fontSize = 18;
        break;
    }

    final button = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppStyles.radiusButton),
        border: variant == AppButtonVariant.outline
            ? Border.all(
                color: isEnabled ? AppColors.primary : AppColors.disabled,
                width: 1.5,
              )
            : null,
        boxShadow: variant == AppButtonVariant.primary && isEnabled
            ? AppStyles.softShadow
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(AppStyles.radiusButton),
          child: Padding(
            padding: padding,
            child: isLoading
                ? SizedBox(
                    width: AppStyles.loadingIndicatorSmall,
                    height: AppStyles.loadingIndicatorSmall,
                    child: CircularProgressIndicator(
                      strokeWidth: AppStyles.loadingIndicatorStrokeWidth,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        foregroundColor,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          size: AppStyles.iconSizeMD,
                          color: foregroundColor,
                        ),
                        const SizedBox(width: AppStyles.spacingSM),
                      ],
                      DefaultTextStyle(
                        style: TextStyle(
                          color: foregroundColor,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                        ),
                        child: child,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    return button;
  }
}

enum AppButtonVariant { primary, secondary, outline, text }

enum AppButtonSize { small, medium, large }

/// Standardized text input field
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.keyboardType,
    this.obscureText = false,
    this.errorText,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      onTap: onTap,
      readOnly: readOnly,
      keyboardType: keyboardType,
      obscureText: obscureText,
      enabled: enabled,
      style: AppTypography.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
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
        errorText: errorText,
        errorStyle: AppTypography.bodySmall.copyWith(color: AppColors.danger),
      ),
    );
  }
}

/// Standardized section header
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final Widget? action;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppStyles.spacingMD),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTypography.sectionTitle),
          if (action != null)
            action!
          else if (actionLabel != null && onActionTap != null)
            TextButton(onPressed: onActionTap, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Standardized empty state widget
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.message,
    this.icon,
    this.action,
  });

  final String message;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppStyles.paddingXXL,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: AppStyles.iconSizeXXXL,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: AppStyles.spacingLG),
            ],
            Text(
              message,
              style: AppTypography.bodyLargeSecondary,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: AppStyles.spacingXL),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Standardized loading indicator
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = AppLoadingSize.medium,
    this.color,
  });

  final AppLoadingSize size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    double strokeWidth;
    double indicatorSize;

    switch (size) {
      case AppLoadingSize.small:
        strokeWidth = 2;
        indicatorSize = 16;
        break;
      case AppLoadingSize.medium:
        strokeWidth = 3;
        indicatorSize = 24;
        break;
      case AppLoadingSize.large:
        strokeWidth = 4;
        indicatorSize = 32;
        break;
    }

    return SizedBox(
      width: indicatorSize,
      height: indicatorSize,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(color ?? AppColors.primary),
      ),
    );
  }
}

enum AppLoadingSize { small, medium, large }

/// Standardized chip/badge widget
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.onTap,
    this.selected = false,
    this.color,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.primary;
    final backgroundColor = selected ? chipColor : chipColor.withOpacity(0.1);
    final textColor = selected ? Colors.white : chipColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyles.spacingMD,
          vertical: AppStyles.spacingSM,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppStyles.radiusChip),
          border: Border.all(
            color: selected ? chipColor : chipColor.withOpacity(0.3),
            width: selected ? 0 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppStyles.iconSizeSM, color: textColor),
              const SizedBox(width: AppStyles.spacingXS),
            ],
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}
