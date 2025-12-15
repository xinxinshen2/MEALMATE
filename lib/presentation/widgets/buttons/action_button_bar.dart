import 'package:flutter/material.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';

/// Standardized action button bar for dialogs and bottom sheets
/// Follows Material Design guidelines: Cancel on left, primary action on right
class ActionButtonBar extends StatelessWidget {
  final String? cancelLabel;
  final String? secondaryLabel;
  final String primaryLabel;
  final VoidCallback? onCancel;
  final VoidCallback? onSecondary;
  final VoidCallback onPrimary;
  final Color? primaryColor;
  final bool isDestructive;
  final bool isDark;

  const ActionButtonBar({
    super.key,
    this.cancelLabel,
    this.secondaryLabel,
    required this.primaryLabel,
    this.onCancel,
    this.onSecondary,
    required this.onPrimary,
    this.primaryColor,
    this.isDestructive = false,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageHorizontal,
        vertical: AppSpacing.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Cancel button (left side)
          if (cancelLabel != null && onCancel != null) ...[
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                minimumSize: const Size(0, 44),
              ),
              child: Text(
                cancelLabel!,
                style: AppTypography.headline.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          
          // Secondary button (middle, optional)
          if (secondaryLabel != null && onSecondary != null) ...[
            TextButton(
              onPressed: onSecondary,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                minimumSize: const Size(0, 44),
              ),
              child: Text(
                secondaryLabel!,
                style: AppTypography.headline.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          
          // Primary button (right side)
          ElevatedButton(
            onPressed: onPrimary,
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive 
                  ? AppColors.error 
                  : (primaryColor ?? AppColors.primary),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusSm,
              ),
            ),
            child: Text(
              primaryLabel,
              style: AppTypography.headline.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Standardized dialog actions widget
/// Use this for AlertDialog actions to ensure consistent layout
class DialogActions extends StatelessWidget {
  final String? cancelLabel;
  final String? secondaryLabel;
  final String primaryLabel;
  final VoidCallback? onCancel;
  final VoidCallback? onSecondary;
  final VoidCallback onPrimary;
  final Color? primaryColor;
  final bool isDestructive;
  final bool isDark;

  const DialogActions({
    super.key,
    this.cancelLabel,
    this.secondaryLabel,
    required this.primaryLabel,
    this.onCancel,
    this.onSecondary,
    required this.onPrimary,
    this.primaryColor,
    this.isDestructive = false,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Cancel button (left side)
        if (cancelLabel != null && onCancel != null) ...[
          TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              minimumSize: const Size(0, 44),
            ),
            child: Text(
              cancelLabel!,
              style: AppTypography.headline.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        
        // Secondary button (middle, optional)
        if (secondaryLabel != null && onSecondary != null) ...[
          TextButton(
            onPressed: onSecondary,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              minimumSize: const Size(0, 44),
            ),
            child: Text(
              secondaryLabel!,
              style: AppTypography.headline.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        
        // Primary button (right side)
        ElevatedButton(
          onPressed: onPrimary,
          style: ElevatedButton.styleFrom(
            backgroundColor: isDestructive 
                ? AppColors.error 
                : (primaryColor ?? AppColors.primary),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: AppSpacing.borderRadiusSm,
            ),
          ),
          child: Text(
            primaryLabel,
            style: AppTypography.headline.copyWith(
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

