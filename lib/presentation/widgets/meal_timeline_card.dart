import 'package:flutter/material.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/data/models/dashboard_model.dart';
import 'package:mealmate/data/models/food_model.dart';

/// Apple-style meal timeline card
/// Shows meal type with icon, calories, and navigation indicator
class MealTimelineCard extends StatelessWidget {
  final MealSummary meal;
  final VoidCallback? onTap;

  const MealTimelineCard({
    super.key,
    required this.meal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mealInfo = _getMealInfo(meal.mealType);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.borderRadiusMd,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            22,
            AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Meal icon - aligned with text baseline
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Icon(
                  mealInfo.icon,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              
              // Meal info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mealInfo.name,
                      style: AppTypography.headline.copyWith(
                        fontSize: 14,
                        color: isDark 
                            ? AppColors.darkTextPrimary 
                            : const Color(0xFF2A2A2A),
                      ),
                    ),
                    if (meal.hasEntries) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${meal.itemCount} ${meal.itemCount == 1 ? 'item' : 'items'}',
                        style: AppTypography.caption1.copyWith(
                          fontSize: 12,
                          color: isDark 
                              ? AppColors.darkTextTertiary 
                              : const Color(0xFF7A7A7A),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              // Calories
              if (meal.hasEntries)
                Text(
                  '${meal.totalCalories}',
                  style: AppTypography.title3.copyWith(
                    color: const Color(0xFF3E8A60),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: isDark 
                        ? AppColors.darkInputBackground 
                        : AppColors.inputBackground,
                    borderRadius: AppSpacing.borderRadiusFull,
                  ),
                  child: Text(
                    '+ Add',
                    style: AppTypography.caption1.copyWith(
                      color: isDark 
                          ? AppColors.darkTextSecondary 
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              
              const SizedBox(width: AppSpacing.sm),
              
              // Arrow
              Icon(
                Icons.chevron_right_rounded,
                color: isDark 
                    ? AppColors.darkTextTertiary 
                    : AppColors.textTertiary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  _MealInfo _getMealInfo(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return _MealInfo(
          name: 'Breakfast',
          icon: Icons.wb_sunny_outlined,
          color: AppColors.breakfastColor,
        );
      case MealType.lunch:
        return _MealInfo(
          name: 'Lunch',
          icon: Icons.restaurant_outlined,
          color: AppColors.lunchColor,
        );
      case MealType.dinner:
        return _MealInfo(
          name: 'Dinner',
          icon: Icons.nightlight_outlined,
          color: AppColors.dinnerColor,
        );
      case MealType.snack:
        return _MealInfo(
          name: 'Snacks',
          icon: Icons.lunch_dining_outlined,
          color: AppColors.snackColor,
        );
    }
  }
}

class _MealInfo {
  final String name;
  final IconData icon;
  final Color color;

  _MealInfo({
    required this.name,
    required this.icon,
    required this.color,
  });
}
