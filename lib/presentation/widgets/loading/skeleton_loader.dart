import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';

/// Skeleton loader with shimmer effect
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark
          ? AppColors.darkSurface
          : AppColors.inputBackground,
      highlightColor: isDark
          ? AppColors.darkSurfaceSecondary
          : AppColors.surface,
      period: const Duration(milliseconds: 1200),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.inputBackground,
          borderRadius: borderRadius ?? AppSpacing.borderRadiusSm,
        ),
      ),
    );
  }
}

/// Skeleton card for recipe/food items
class SkeletonCard extends StatelessWidget {
  final bool isHorizontal;

  const SkeletonCard({
    super.key,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (isHorizontal) {
      return Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: AppSpacing.borderRadiusMd,
        ),
        child: Row(
          children: [
            SkeletonLoader(
              width: 80,
              height: 80,
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(
                    width: double.infinity,
                    height: 16,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SkeletonLoader(
                    width: 120,
                    height: 14,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader(
            width: double.infinity,
            height: 200,
            borderRadius: BorderRadius.only(
              topLeft: AppSpacing.borderRadiusMd.topLeft,
              topRight: AppSpacing.borderRadiusMd.topRight,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(
                  width: double.infinity,
                  height: 18,
                ),
                const SizedBox(height: AppSpacing.sm),
                SkeletonLoader(
                  width: 150,
                  height: 14,
                ),
                const SizedBox(height: AppSpacing.sm),
                SkeletonLoader(
                  width: 100,
                  height: 14,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton list for loading states
class SkeletonList extends StatelessWidget {
  final int itemCount;
  final bool isHorizontal;

  const SkeletonList({
    super.key,
    this.itemCount = 3,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        itemCount,
        (index) => SkeletonCard(isHorizontal: isHorizontal),
      ),
    );
  }
}

