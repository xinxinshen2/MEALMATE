import 'package:flutter/material.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';

/// Compact macro nutrient card with progress indicator
/// Apple-style design with rounded corners and subtle colors
class MacroCard extends StatelessWidget {
  final String label;
  final double value;
  final double goal;
  final String unit;
  final Color color;
  final IconData icon;

  const MacroCard({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
    required this.unit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percentage = goal > 0 ? (value / goal).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon and label
          Row(
            children: [
              Icon(
                icon,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.caption1.copyWith(
                    fontSize: 12,
                    color: isDark 
                        ? AppColors.darkTextSecondary 
                        : const Color(0xFF5A5A5A),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          
          // Value
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value.toInt().toString(),
                  style: AppTypography.title3.copyWith(
                    fontSize: 14,
                    color: isDark 
                        ? AppColors.darkTextPrimary 
                        : const Color(0xFF2A2A2A),
                  ),
                ),
                TextSpan(
                  text: '/${goal.toInt()}$unit',
                  style: AppTypography.caption1.copyWith(
                    fontSize: 12,
                    color: isDark 
                        ? AppColors.darkTextTertiary 
                        : const Color(0xFF7A7A7A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          
          // Progress bar
          ClipRRect(
            borderRadius: AppSpacing.borderRadiusFull,
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: isDark 
                  ? AppColors.darkInputBackground 
                  : AppColors.inputBackground,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }
}
