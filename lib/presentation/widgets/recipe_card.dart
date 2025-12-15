import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/data/models/recipe_model.dart';

/// Apple-style recipe card with image, title, and metadata
class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback? onTap;

  const RecipeCard({
    super.key,
    required this.recipe,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 260,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: isDark ? null : [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fixed height image area
            SizedBox(
              height: 160,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: recipe.imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: recipe.imageUrl!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: isDark 
                                  ? AppColors.darkInputBackground 
                                  : AppColors.inputBackground,
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: isDark 
                                  ? AppColors.darkInputBackground 
                                  : AppColors.inputBackground,
                              child: Center(
                                child: Icon(
                                  Icons.restaurant_rounded,
                                  size: 40,
                                  color: isDark 
                                      ? AppColors.darkTextTertiary 
                                      : AppColors.textTertiary,
                                ),
                              ),
                            ),
                          )
                        : Container(
                            width: double.infinity,
                            height: double.infinity,
                            color: isDark 
                                ? AppColors.darkInputBackground 
                                : AppColors.inputBackground,
                            child: Center(
                              child: Icon(
                                Icons.restaurant_outlined,
                                size: 40,
                                color: isDark 
                                    ? AppColors.darkTextTertiary 
                                    : const Color(0xFF7A7A7A),
                              ),
                            ),
                          ),
                  ),
                  // Favorite button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3E8A60).withOpacity(0.11),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        recipe.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 16,
                        color: const Color(0xFF3E8A60),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 10),
            
            // Expanded title area
            Expanded(
              child: Text(
                recipe.name,
                style: AppTypography.headline.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDark 
                      ? AppColors.darkTextPrimary 
                      : const Color(0xFF2A2A2A),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            const SizedBox(height: 6),
            
            // Bottom fixed row (calorie left, time right)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left: Calorie icon + text
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -1),
                      child: Icon(
                        Icons.whatshot_outlined,
                        size: 14,
                        color: isDark 
                            ? AppColors.darkTextSecondary 
                            : const Color(0xFF4CAF50),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${recipe.caloriesPerServing}',
                      style: AppTypography.caption1.copyWith(
                        fontSize: 13,
                        color: isDark 
                            ? AppColors.darkTextSecondary 
                            : const Color(0xFF5A5A5A),
                      ),
                    ),
                  ],
                ),
                
                // Right: Time icon + text
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -1),
                      child: Icon(
                        Icons.schedule_outlined,
                        size: 14,
                        color: isDark 
                            ? AppColors.darkTextSecondary 
                            : const Color(0xFF4CAF50),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${recipe.totalTimeMin}m',
                      style: AppTypography.caption1.copyWith(
                        fontSize: 13,
                        color: isDark 
                            ? AppColors.darkTextSecondary 
                            : const Color(0xFF5A5A5A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
