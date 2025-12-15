import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/data/models/food_model.dart';
import 'package:mealmate/data/models/pantry_model.dart';
import 'package:mealmate/data/models/recipe_model.dart';
import 'package:mealmate/data/repositories/pantry_repository.dart';
import 'package:mealmate/data/repositories/shopping_list_repository.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/providers/recipe_provider.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;
import 'package:uuid/uuid.dart';
import 'package:mealmate/core/utils/unit_converter.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeAsync = ref.watch(recipeDetailProvider(recipeId));
    final settings = ref.watch(appSettingsProvider);

    return recipeAsync.when(
      data: (recipe) {
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Recipe not found')),
          );
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Hero Image with AppBar
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: recipe.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: recipe.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppColors.primary.withAlpha(51),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: AppColors.primary.withAlpha(51),
                            child: const Icon(
                              Icons.restaurant,
                              size: 64,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.primary.withAlpha(51),
                          child: const Icon(
                            Icons.restaurant,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: recipe.isFavorite ? Colors.red : Colors.white,
                    ),
                    onPressed: () {
                      ref.read(toggleFavoriteProvider)(recipeId, recipe.isFavorite);
                      EnhancedSnackBar.showSuccess(
                        context,
                        message: recipe.isFavorite 
                                ? 'Removed from favorites' 
                                : 'Added to favorites',
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () {
                      _showShareDialog(context, recipe.name, recipe.caloriesPerServing);
                    },
                  ),
                ],
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(recipe.name, style: AppTypography.headline2),
                      const SizedBox(height: 8),

                      // Info Chips
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _buildInfoChip(
                            Icons.timer,
                            '${recipe.totalTimeMin} min',
                          ),
                          _buildInfoChip(
                            Icons.signal_cellular_alt,
                            recipe.difficulty.displayName,
                          ),
                          _buildInfoChip(
                            Icons.people,
                            '${recipe.servings} servings',
                          ),
                          if (recipe.caloriesPerServing != null)
                            _buildInfoChip(
                              Icons.local_fire_department,
                              '${recipe.caloriesPerServing} kcal',
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Nutrition Card
                      if (recipe.caloriesPerServing != null)
                        _buildNutritionCard(recipe),

                      const SizedBox(height: 24),

                      // Description
                      if (recipe.description != null) ...[
                        const Text('Description', style: AppTypography.headline4),
                        const SizedBox(height: 8),
                        Text(recipe.description!, style: AppTypography.body1),
                        const SizedBox(height: 24),
                      ],

                      // Ingredients
                      Text(
                        'Ingredients (${recipe.ingredients.length})',
                        style: AppTypography.headline4,
                      ),
                      const SizedBox(height: 12),
                      ...recipe.ingredients.map((ingredient) => _IngredientItem(
                            ingredient: ingredient,
                            recipeId: recipe.id,
                            unitSystem: settings.units,
                          )),
                      const SizedBox(height: 24),

                      // Instructions
                      const Text('Instructions', style: AppTypography.headline4),
                      const SizedBox(height: 12),
                      ...recipe.steps.map((step) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${step.stepNumber}',
                                      style: AppTypography.caption.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        step.instruction,
                                        style: AppTypography.body1,
                                      ),
                                      if (step.durationMin != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            '⏱ ${step.durationMin} min',
                                            style: AppTypography.caption,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () {
                  _showAddToMealLogDialog(context, ref, recipe);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Add to Today\'s Meal Log'),
              ),
            ),
          ),
        );
      },
      loading: () => Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: SkeletonList(itemCount: 5),
        ),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: AppColors.error),
              SizedBox(height: 16),
              Text('Error loading recipe', style: AppTypography.body1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(dynamic recipe) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(26),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nutrition per serving', style: AppTypography.subtitle2),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNutrientItem('Calories', '${recipe.caloriesPerServing}', 'kcal'),
              if (recipe.proteinG != null)
                _buildNutrientItem('Protein', '${recipe.proteinG!.round()}', 'g'),
              if (recipe.carbsG != null)
                _buildNutrientItem('Carbs', '${recipe.carbsG!.round()}', 'g'),
              if (recipe.fatG != null)
                _buildNutrientItem('Fat', '${recipe.fatG!.round()}', 'g'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientItem(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.statsSmall.copyWith(color: AppColors.primary),
        ),
        Text(unit, style: AppTypography.caption),
        const SizedBox(height: 4),
        Text(label, style: AppTypography.caption),
      ],
    );
  }

  void _showShareDialog(BuildContext context, String recipeName, int? calories) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shareText = 'Check out this recipe: $recipeName${calories != null ? ' ($calories kcal)' : ''} - MealMate';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          'Share Recipe',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shareText,
                style: AppTypography.body1.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareOption(context, Icons.copy_rounded, 'Copy', () {
                    Navigator.pop(context);
                    EnhancedSnackBar.showSuccess(
                      context,
                      message: 'Recipe link copied!',
                    );
                  }),
                  _buildShareOption(context, Icons.message_rounded, 'Message', () {
                    Navigator.pop(context);
                    EnhancedSnackBar.showInfo(
                      context,
                      message: 'Opening Messages...',
                    );
                  }),
                  _buildShareOption(context, Icons.more_horiz_rounded, 'More', () {
                    Navigator.pop(context);
                    EnhancedSnackBar.showInfo(
                      context,
                      message: 'Share options coming soon!',
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareOption(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddToMealLogDialog(
    BuildContext context,
    WidgetRef ref,
    Recipe recipe,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userId = ref.read(currentUserIdProvider);
    
    if (userId.isEmpty) {
      EnhancedSnackBar.showWarning(
        context,
        message: 'Please log in to add meals',
      );
      return;
    }

    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusLg),
          ),
        ),
        padding: EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkDivider : AppColors.separator,
                borderRadius: AppSpacing.borderRadiusFull,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            
            // Title
            Text(
              'Add to Meal',
              style: AppTypography.title2.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            
            // Scrollable content
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                      child: Text(
                        'Select which meal to add "${recipe.name}"',
                        style: AppTypography.body.copyWith(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    
                    // Meal type options
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: MealType.values.map((mealType) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(26),
                                  borderRadius: AppSpacing.borderRadiusSm,
                                ),
                                child: Center(
                                  child: Text(
                                    mealType.emoji,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontFamilyFallback: [
                                        'Apple Color Emoji',
                                        'Segoe UI Emoji',
                                        'Noto Color Emoji',
                                        'EmojiOne Color',
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              title: Text(
                                mealType.displayName,
                                style: AppTypography.headline.copyWith(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                Navigator.pop(context);
                                _addRecipeToMealLog(context, ref, recipe, mealType);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addRecipeToMealLog(
    BuildContext context,
    WidgetRef ref,
    Recipe recipe,
    MealType mealType,
  ) async {
    final userId = ref.read(currentUserIdProvider);
    
    if (userId.isEmpty) {
      EnhancedSnackBar.showWarning(
        context,
        message: 'Please log in to add meals',
      );
      return;
    }

    try {
      // Check ingredients availability and deduct from pantry
      final pantryRepo = PantryRepository();
      final shoppingListRepo = ShoppingListRepository();
      final missingIngredients = <Map<String, dynamic>>[];
      int deductedCount = 0;

      // Check each ingredient and deduct from pantry if available
      // Optimized to reduce database calls by getting pantry item once
      for (final ingredient in recipe.ingredients) {
        // Get pantry item once (case-insensitive matching)
        final pantryItem = await pantryRepo.getPantryItem(
          userId,
          ingredient.ingredientName,
          ingredient.unit,
        );

        if (pantryItem != null && pantryItem.quantity >= ingredient.quantity) {
          // User has enough - deduct the required quantity
          final deducted = await pantryRepo.deductIngredient(
            userId,
            ingredient.ingredientName,
            ingredient.quantity,
            ingredient.unit,
          );
          if (deducted) {
            deductedCount++;
          }
        } else if (pantryItem != null && pantryItem.quantity > 0) {
          // User has some but not enough - deduct what they have
          await pantryRepo.deductIngredient(
            userId,
            ingredient.ingredientName,
            pantryItem.quantity,
            ingredient.unit,
          );
          deductedCount++;

          // Calculate what's still needed
          final neededQuantity = ingredient.quantity - pantryItem.quantity;
          missingIngredients.add({
            'name': ingredient.ingredientName,
            'quantity': neededQuantity,
            'unit': ingredient.unit,
            'priority': 1, // High priority for recipe ingredients
          });
        } else {
          // User doesn't have this ingredient at all
          missingIngredients.add({
            'name': ingredient.ingredientName,
            'quantity': ingredient.quantity,
            'unit': ingredient.unit,
            'priority': 1, // High priority for recipe ingredients
          });
        }
      }

      // If there are missing ingredients, ask user if they want to add to shopping list
      if (missingIngredients.isNotEmpty) {
        final shouldAdd = await _showMissingIngredientsDialog(
          context,
          recipe.name,
          missingIngredients,
        );

        if (shouldAdd == true) {
          // Add missing ingredients to shopping list
          await shoppingListRepo.addMissingIngredients(
            userId,
            recipe.id,
            missingIngredients,
          );

          if (context.mounted) {
            EnhancedSnackBar.showInfo(
              context,
              message: 'Added ${missingIngredients.length} missing ingredients to shopping list',
            );
            // Navigate to shopping list after a short delay
            Future.delayed(const Duration(milliseconds: 500), () {
              if (context.mounted) {
                context.push('/shopping-list');
              }
            });
          }
        } else if (shouldAdd == false) {
          // User cancelled, don't add to meal log
          return;
        }
        // If shouldAdd is null, continue to add to meal log anyway
      } else if (deductedCount > 0 && context.mounted) {
        // Show message if ingredients were deducted from pantry
        EnhancedSnackBar.showSuccess(
          context,
          message: 'Used $deductedCount ingredient${deductedCount > 1 ? 's' : ''} from your pantry',
        );
      }

      final addFoodEntry = ref.read(addFoodEntryProvider);

      // Create FoodEntry from recipe
      final entry = FoodEntry(
        id: const Uuid().v4(),
        userId: userId,
        foodId: null,
        mealType: mealType,
        servingQuantity: 1.0,
        calories: recipe.caloriesPerServing?.toInt() ?? 0,
        proteinG: recipe.proteinG ?? 0.0,
        carbsG: recipe.carbsG ?? 0.0,
        fatG: recipe.fatG ?? 0.0,
        customFoodName: recipe.name,
        loggedAt: DateTime.now(),
        createdAt: DateTime.now(),
      );

      // Add to meal log
      await addFoodEntry(entry);

      // Show success message
      if (context.mounted) {
        EnhancedSnackBar.showSuccess(
          context,
          message: 'Added ${recipe.name} to ${mealType.displayName}',
        );

        // Navigate back to dashboard
        context.go('/');
      }
    } catch (e) {
      print('Error adding recipe to meal log: $e');
      if (context.mounted) {
        EnhancedSnackBar.showError(
          context,
          message: 'Failed to add meal: ${e.toString()}',
        );
      }
    }
  }

  Future<bool?> _showMissingIngredientsDialog(
    BuildContext context,
    String recipeName,
    List<Map<String, dynamic>> missingIngredients,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Row(
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              color: AppColors.warning,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Missing Ingredients',
                style: AppTypography.title2.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You don\'t have all the ingredients for "$recipeName".',
                  style: AppTypography.body.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Missing ingredients:',
                  style: AppTypography.headline.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ...missingIngredients.map((ingredient) {
                  final quantityStr = (ingredient['quantity'] as num) ==
                          (ingredient['quantity'] as num).roundToDouble()
                      ? (ingredient['quantity'] as num).round().toString()
                      : (ingredient['quantity'] as num).toString();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      children: [
                        Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            '$quantityStr ${ingredient['unit']} ${ingredient['name']}',
                            style: AppTypography.body.copyWith(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Would you like to add these to your shopping list?',
                  style: AppTypography.subhead.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            secondaryLabel: 'Add Anyway',
            primaryLabel: 'Add to Shopping List',
            onCancel: () => Navigator.pop(context, false),
            onSecondary: () => Navigator.pop(context, null),
            onPrimary: () => Navigator.pop(context, true),
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

/// Widget to display an ingredient with pantry status and quick add button
class _IngredientItem extends ConsumerStatefulWidget {
  final RecipeIngredient ingredient;
  final String recipeId;
  final String unitSystem;

  const _IngredientItem({
    required this.ingredient,
    required this.recipeId,
    required this.unitSystem,
  });

  @override
  ConsumerState<_IngredientItem> createState() => _IngredientItemState();
}

class _IngredientItemState extends ConsumerState<_IngredientItem> {
  PantryItem? _pantryItem;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPantryStatus();
  }

  Future<void> _loadPantryStatus() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId.isEmpty) {
      if (mounted) {
        setState(() => _pantryItem = null);
      }
      return;
    }

    try {
      final pantryRepo = PantryRepository();
      // Use exact match for ingredient name and unit
      final item = await pantryRepo.getPantryItem(
        userId,
        widget.ingredient.ingredientName.trim(),
        widget.ingredient.unit.trim(),
      );
      if (mounted) {
        setState(() {
          _pantryItem = item;
          // Debug: log if item is found when it shouldn't be
          if (item != null) {
            debugPrint('Pantry item found: ${item.ingredientName} - ${item.quantity} ${item.unit}');
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading pantry status: $e');
      if (mounted) {
        setState(() => _pantryItem = null);
      }
    }
  }

  bool get _hasEnough {
    if (_pantryItem == null) return false;
    
    // Convert ingredient to display units for comparison
    final converted = UnitConverter.convertRecipeIngredient(
      widget.ingredient.quantity,
      widget.ingredient.unit,
      widget.unitSystem,
    );
    final convertedQuantity = converted['quantity'] as double;
    final convertedUnit = converted['unit'] as String;
    
    // Convert pantry item to same unit system for comparison
    final pantryConverted = UnitConverter.convertRecipeIngredient(
      _pantryItem!.quantity,
      _pantryItem!.unit,
      widget.unitSystem,
    );
    final pantryConvertedQuantity = pantryConverted['quantity'] as double;
    final pantryConvertedUnit = pantryConverted['unit'] as String;
    
    // Compare using converted units
    if (pantryConvertedUnit.toLowerCase() != convertedUnit.toLowerCase()) {
      return false;
    }
    return pantryConvertedQuantity >= convertedQuantity;
  }

  bool get _hasSome {
    if (_pantryItem == null) return false;
    
    // Convert pantry item to display units
    final pantryConverted = UnitConverter.convertRecipeIngredient(
      _pantryItem!.quantity,
      _pantryItem!.unit,
      widget.unitSystem,
    );
    final pantryConvertedUnit = pantryConverted['unit'] as String;
    
    // Convert ingredient to display units
    final converted = UnitConverter.convertRecipeIngredient(
      widget.ingredient.quantity,
      widget.ingredient.unit,
      widget.unitSystem,
    );
    final convertedUnit = converted['unit'] as String;
    
    // Compare units
    if (pantryConvertedUnit.toLowerCase() != convertedUnit.toLowerCase()) {
      return false;
    }
    return pantryConverted['quantity'] as double > 0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: _hasEnough
                  ? AppColors.success
                  : (_hasSome ? AppColors.warning : AppColors.error),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  UnitConverter.formatRecipeIngredient(
                    widget.ingredient.quantity,
                    widget.ingredient.unit,
                    widget.unitSystem,
                  ) + ' ${widget.ingredient.ingredientName}' + 
                  (widget.ingredient.notes != null ? ', ${widget.ingredient.notes}' : ''),
                  style: AppTypography.body1,
                ),
                // Show pantry status with converted units
                if (_pantryItem != null)
                  Builder(
                    builder: (context) {
                      // Convert both to display units
                      final ingredientConverted = UnitConverter.convertRecipeIngredient(
                        widget.ingredient.quantity,
                        widget.ingredient.unit,
                        widget.unitSystem,
                      );
                      final pantryConverted = UnitConverter.convertRecipeIngredient(
                        _pantryItem!.quantity,
                        _pantryItem!.unit,
                        widget.unitSystem,
                      );
                      
                      final ingredientUnit = ingredientConverted['unit'] as String;
                      final pantryUnit = pantryConverted['unit'] as String;
                      
                      // Check if units match after conversion
                      if (ingredientUnit.toLowerCase() == pantryUnit.toLowerCase()) {
                        return Text(
                          _hasEnough
                              ? '✓ You have enough'
                              : 'You have ${UnitConverter.formatRecipeIngredient(_pantryItem!.quantity, _pantryItem!.unit, widget.unitSystem)} (need ${UnitConverter.formatRecipeIngredient(widget.ingredient.quantity, widget.ingredient.unit, widget.unitSystem)})',
                          style: AppTypography.caption.copyWith(
                            color: _hasEnough
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        );
                      } else {
                        // Units don't match even after conversion
                        return Text(
                          'Unit mismatch: ${pantryUnit} vs ${ingredientUnit}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.warning,
                          ),
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
          if (!_hasEnough)
            IconButton(
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_circle_outline_rounded),
              color: AppColors.primary,
              onPressed: _isLoading ? null : () => _addToPantry(context, isDark),
              tooltip: 'Add to Pantry',
            ),
        ],
      ),
    );
  }

  Future<void> _addToPantry(BuildContext context, bool isDark) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId.isEmpty) {
      EnhancedSnackBar.showWarning(
        context,
        message: 'Please log in to add to pantry',
      );
      return;
    }

    setState(() => _isLoading = true);
    HapticFeedback.lightImpact();

    try {
      final pantryRepo = PantryRepository();
      final shoppingListRepo = ShoppingListRepository();
      
      // Check if item already exists in pantry
      final existingItem = await pantryRepo.getPantryItem(
        userId,
        widget.ingredient.ingredientName.trim(),
        widget.ingredient.unit.trim(),
      );

      if (existingItem != null) {
        // Item exists in pantry, add to pantry (increase quantity)
        final newQuantity = existingItem.quantity + widget.ingredient.quantity;

        final pantryItem = PantryItem(
          id: existingItem.id,
          userId: userId,
          ingredientName: widget.ingredient.ingredientName.trim(),
          quantity: newQuantity,
          unit: widget.ingredient.unit.trim(),
          notes: widget.ingredient.notes,
          createdAt: existingItem.createdAt,
          updatedAt: DateTime.now(),
        );

        await pantryRepo.upsertPantryItem(pantryItem);
        // Reload status to update UI
        await _loadPantryStatus();

        if (mounted) {
          EnhancedSnackBar.showSuccess(
            context,
            message: 'Added ${widget.ingredient.displayText} to pantry',
          );
        }
      } else {
        // Item doesn't exist in pantry, add to shopping list instead
        final shoppingListItem = ShoppingListItem(
          id: const Uuid().v4(),
          userId: userId,
          ingredientName: widget.ingredient.ingredientName.trim(),
          quantity: widget.ingredient.quantity,
          unit: widget.ingredient.unit.trim(),
          recipeId: null,
          priority: 2, // Medium priority for manually added items
          isCompleted: false,
          createdAt: DateTime.now(),
          completedAt: null,
        );
        await shoppingListRepo.addShoppingListItem(shoppingListItem);

        if (mounted) {
          EnhancedSnackBar.showInfo(
            context,
            message: 'Added ${widget.ingredient.displayText} to shopping list',
          );
          // Navigate to shopping list after a short delay
          Future.delayed(const Duration(milliseconds: 500), () {
            if (context.mounted) {
              context.push('/shopping-list');
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error adding to pantry/shopping list: $e');
      if (mounted) {
        EnhancedSnackBar.showError(
          context,
          message: 'Failed to add: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
