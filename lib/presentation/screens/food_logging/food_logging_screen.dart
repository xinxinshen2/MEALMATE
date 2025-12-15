import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/data/models/food_model.dart';
import 'package:mealmate/data/models/recipe_model.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/providers/recipe_provider.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;
import 'package:mealmate/presentation/screens/meals/meal_detail_screen.dart';
import 'package:uuid/uuid.dart';

class FoodLoggingScreen extends ConsumerStatefulWidget {
  final String? initialMealType;

  const FoodLoggingScreen({super.key, this.initialMealType});

  @override
  ConsumerState<FoodLoggingScreen> createState() => _FoodLoggingScreenState();
}

class _FoodLoggingScreenState extends ConsumerState<FoodLoggingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    int initialIndex = 0;
    if (widget.initialMealType != null && widget.initialMealType!.isNotEmpty) {
      // Find matching meal type using enum name
      // Use toString().split('.').last for compatibility
      initialIndex = MealType.values.indexWhere((e) {
        final enumName = e.toString().split('.').last;
        return enumName == widget.initialMealType;
      });
      if (initialIndex < 0) {
        initialIndex = 0; // Default to first tab if not found
      }
    }
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: initialIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Food'),
        bottom: TabBar(
          controller: _tabController,
          tabs: MealType.values.map((type) {
            return Tab(
              text: type.displayName,
              icon: Text(
                type.emoji,
                style: const TextStyle(
                  fontFamilyFallback: [
                    'Apple Color Emoji',
                    'Segoe UI Emoji',
                    'Noto Color Emoji',
                  ],
                ),
              ),
            );
          }).toList(),
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search foods and recipes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(recipeSearchQueryProvider.notifier).state = '';
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                ref.read(recipeSearchQueryProvider.notifier).state = value;
                setState(() {});
              },
            ),
          ),

          // Input Options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildInputOption(
                    icon: Icons.camera_alt,
                    label: 'AI Scan',
                    color: AppColors.primary,
                    onTap: () => context.push('/ai-camera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInputOption(
                    icon: Icons.edit,
                    label: 'Manual',
                    color: AppColors.accent,
                    onTap: () => _showManualEntrySheet(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: MealType.values.map((type) {
                return _buildContent(type);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withAlpha(26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(77)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(MealType mealType) {
    final searchQuery = _searchController.text.trim();
    final recipesAsync = ref.watch(recipesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // If there's a search query, show recipes and foods
    if (searchQuery.isNotEmpty) {
      return recipesAsync.when(
        data: (recipes) {
          // Sample foods that match search (in real app, fetch from repository)
          final matchingFoods = _getMatchingFoods(searchQuery);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Recipes Section
                if (recipes.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.restaurant_menu_rounded,
                        size: 20,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Recipes',
                        style: AppTypography.title3.copyWith(
                          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...recipes.map((recipe) => _buildRecipeItem(recipe, mealType, isDark)),
                  const SizedBox(height: 24),
                ],

                // Foods Section
                if (matchingFoods.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.restaurant,
                        size: 20,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Foods',
                        style: AppTypography.title3.copyWith(
                          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...matchingFoods.map((food) => _buildFoodItem(food, mealType)),
                ],

                // Empty state
                if (recipes.isEmpty && matchingFoods.isEmpty) ...[
                  const SizedBox(height: 48),
                  Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 64,
                          color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No results found',
                          style: AppTypography.title3.copyWith(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try a different search term',
                          style: AppTypography.body.copyWith(
                            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: SkeletonList(itemCount: 3, isHorizontal: true),
        ),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      );
    }

    // No search query - show default food list
    final sampleFoods = [
      _FoodItem(name: 'Apple', calories: 95, serving: '1 medium'),
      _FoodItem(name: 'Oatmeal', calories: 150, serving: '1 cup cooked'),
      _FoodItem(name: 'Greek Yogurt', calories: 120, serving: '150g'),
      _FoodItem(name: 'Grilled Chicken', calories: 165, serving: '100g'),
      _FoodItem(name: 'Brown Rice', calories: 218, serving: '1 cup'),
      _FoodItem(name: 'Banana', calories: 105, serving: '1 medium'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent',
            style: AppTypography.title3.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...sampleFoods.take(3).map((food) => _buildFoodItem(food, mealType)),
          const SizedBox(height: 24),
          Text(
            'Favorites',
            style: AppTypography.title3.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...sampleFoods.skip(3).map((food) => _buildFoodItem(food, mealType)),
        ],
      ),
    );
  }

  List<_FoodItem> _getMatchingFoods(String query) {
    final allFoods = [
      _FoodItem(name: 'Apple', calories: 95, serving: '1 medium'),
      _FoodItem(name: 'Oatmeal', calories: 150, serving: '1 cup cooked'),
      _FoodItem(name: 'Greek Yogurt', calories: 120, serving: '150g'),
      _FoodItem(name: 'Grilled Chicken', calories: 165, serving: '100g'),
      _FoodItem(name: 'Brown Rice', calories: 218, serving: '1 cup'),
      _FoodItem(name: 'Banana', calories: 105, serving: '1 medium'),
      _FoodItem(name: 'Salmon', calories: 206, serving: '100g'),
      _FoodItem(name: 'Broccoli', calories: 55, serving: '1 cup'),
      _FoodItem(name: 'Eggs', calories: 155, serving: '2 large'),
      _FoodItem(name: 'Avocado', calories: 234, serving: '1 medium'),
    ];

    final lowerQuery = query.toLowerCase();
    return allFoods.where((food) {
      return food.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  Widget _buildRecipeItem(Recipe recipe, MealType mealType, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.sm),
        leading: recipe.imageUrl != null
            ? ClipRRect(
                borderRadius: AppSpacing.borderRadiusSm,
                child: Image.network(
                  recipe.imageUrl!,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(26),
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: Icon(
                      Icons.restaurant_menu,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              )
            : Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(26),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Icon(
                  Icons.restaurant_menu,
                  color: AppColors.primary,
                ),
              ),
        title: Text(
          recipe.name,
          style: AppTypography.subtitle1.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        subtitle: recipe.description != null && recipe.description!.isNotEmpty
            ? Text(
                recipe.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
              )
            : null,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${recipe.caloriesPerServing ?? 0}',
              style: AppTypography.title3.copyWith(
                color: AppColors.primary,
              ),
            ),
            Text(
              'kcal',
              style: AppTypography.caption2.copyWith(
                color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              ),
            ),
          ],
        ),
        onTap: () {
          HapticFeedback.mediumImpact();
          _addRecipeToMealLog(recipe, mealType);
        },
      ),
    );
  }

  void _addRecipeToMealLog(Recipe recipe, MealType mealType) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId.isEmpty) {
      EnhancedSnackBar.showWarning(
        context,
        message: 'Please log in to add meals',
      );
      return;
    }

    // Show confirmation dialog
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirmed = await showDialog<bool>(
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
              Icons.restaurant_menu_rounded,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Add Recipe',
                style: AppTypography.title2.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add "${recipe.name}" to ${mealType.displayName}?',
                style: AppTypography.body.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNutritionInfo('Calories', '${recipe.caloriesPerServing ?? 0}', isDark),
                    _buildNutritionInfo('Protein', '${recipe.proteinG?.toStringAsFixed(1) ?? '0.0'}g', isDark),
                    _buildNutritionInfo('Carbs', '${recipe.carbsG?.toStringAsFixed(1) ?? '0.0'}g', isDark),
                    _buildNutritionInfo('Fat', '${recipe.fatG?.toStringAsFixed(1) ?? '0.0'}g', isDark),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: 'Add',
            onCancel: () => Navigator.pop(context, false),
            onPrimary: () => Navigator.pop(context, true),
            isDark: isDark,
          ),
        ],
      ),
    ).then((_){
      ref.read(recipeSearchQueryProvider.notifier).state = '';
      return _;
    });

    if (confirmed != true) return;

    try {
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

      // Invalidate meal entries provider to refresh meal detail screens
      ref.invalidate(mealEntriesProvider(mealType));

      // Show success message
      EnhancedSnackBar.showSuccess(
        context,
        message: 'Added ${recipe.name} to ${mealType.displayName}',
      );

      // Navigate back
      context.pop();
    } catch (e) {
      EnhancedSnackBar.showError(
        context,
        message: 'Failed to add meal: ${e.toString()}',
      );
    }
  }

  Widget _buildNutritionInfo(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.caption1.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption2.copyWith(
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildFoodItem(_FoodItem food, MealType mealType) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.restaurant,
            color: AppColors.primary,
          ),
        ),
        title: Text(food.name, style: AppTypography.subtitle1),
        subtitle: Text(food.serving, style: AppTypography.caption),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${food.calories}',
              style: AppTypography.statsSmall.copyWith(
                color: AppColors.accent,
              ),
            ),
            const Text('kcal', style: AppTypography.caption),
          ],
        ),
        onTap: () {
          HapticFeedback.mediumImpact();
          _addFoodEntry(food, mealType);
        },
      ),
    );
  }

  void _addFoodEntry(_FoodItem food, MealType mealType) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId.isEmpty) {
      EnhancedSnackBar.showWarning(
        context,
        message: 'Please log in to add meals',
      );
      return;
    }

    // Show confirmation dialog
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirmed = await showDialog<bool>(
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
              Icons.restaurant_rounded,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Add Food',
                style: AppTypography.title2.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add "${food.name}" to ${mealType.displayName}?',
                style: AppTypography.body.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${food.calories} kcal',
                      style: AppTypography.title3.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (food.serving.isNotEmpty) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '• ${food.serving}',
                        style: AppTypography.caption1.copyWith(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: 'Add',
            onCancel: () => Navigator.pop(context, false),
            onPrimary: () => Navigator.pop(context, true),
            isDark: isDark,
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final addFoodEntry = ref.read(addFoodEntryProvider);
    
    // Create a FoodEntry from the _FoodItem
    final entry = FoodEntry(
      id: const Uuid().v4(),
      userId: userId,
      mealType: mealType,
      servingQuantity: 1.0,
      calories: food.calories,
      customFoodName: food.name,
      loggedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );
    
    // Add the food entry - this will automatically invalidate dashboard
    await addFoodEntry(entry);
    
    // Invalidate meal entries provider to refresh meal detail screens
    ref.invalidate(mealEntriesProvider(mealType));
    
    EnhancedSnackBar.showSuccess(
      context,
      message: 'Added ${food.name} to ${mealType.displayName}',
    );
    context.pop();
  }

  void _showManualEntrySheet(BuildContext context) {
    final nameController = TextEditingController();
    final caloriesController = TextEditingController();
    final proteinController = TextEditingController();
    final carbsController = TextEditingController();
    final fatController = TextEditingController();
    final currentMealType = MealType.values[_tabController.index];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Manual Entry', style: AppTypography.headline3),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Food Name',
                  hintText: 'e.g., Homemade Pasta',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: caloriesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calories',
                  suffixText: 'kcal',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: proteinController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Protein',
                        suffixText: 'g',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: carbsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Carbs',
                        suffixText: 'g',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: fatController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Fat',
                        suffixText: 'g',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final calories = int.tryParse(caloriesController.text) ?? 0;
                    final protein = double.tryParse(proteinController.text) ?? 0;
                    final carbs = double.tryParse(carbsController.text) ?? 0;
                    final fat = double.tryParse(fatController.text) ?? 0;
                    
                    if (name.isEmpty || calories <= 0) {
                      EnhancedSnackBar.showWarning(
                        sheetContext,
                        message: 'Please enter food name and calories',
                      );
                      return;
                    }

                    // Show confirmation dialog
                    final isDark = Theme.of(context).brightness == Brightness.dark;
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
                        shape: app_dialog.AppDialogTheme.shape,
                        titlePadding: app_dialog.AppDialogTheme.titlePadding,
                        contentPadding: app_dialog.AppDialogTheme.contentPadding,
                        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
                        title: Row(
                          children: [
                            Icon(
                              Icons.edit_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Add Food',
                                style: AppTypography.title2.copyWith(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        content: SizedBox(
                          width: app_dialog.AppDialogTheme.getDialogWidth(context),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add "$name" to ${currentMealType.displayName}?',
                                style: AppTypography.body.copyWith(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
                                  borderRadius: AppSpacing.borderRadiusSm,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildNutritionInfo('Calories', '$calories', isDark),
                                    if (protein > 0) _buildNutritionInfo('Protein', '${protein.toStringAsFixed(1)}g', isDark),
                                    if (carbs > 0) _buildNutritionInfo('Carbs', '${carbs.toStringAsFixed(1)}g', isDark),
                                    if (fat > 0) _buildNutritionInfo('Fat', '${fat.toStringAsFixed(1)}g', isDark),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          DialogActions(
                            cancelLabel: 'Cancel',
                            primaryLabel: 'Add',
                            onCancel: () => Navigator.pop(dialogContext, false),
                            onPrimary: () => Navigator.pop(dialogContext, true),
                            isDark: isDark,
                          ),
                        ],
                      ),
                    );

                    if (confirmed != true) return;

                    HapticFeedback.mediumImpact();
                    final userId = ref.read(currentUserIdProvider);
                    final addFoodEntry = ref.read(addFoodEntryProvider);
                    
                    final entry = FoodEntry(
                      id: const Uuid().v4(),
                      userId: userId,
                      mealType: currentMealType,
                      servingQuantity: 1.0,
                      calories: calories,
                      proteinG: protein,
                      carbsG: carbs,
                      fatG: fat,
                      customFoodName: name,
                      loggedAt: DateTime.now(),
                      createdAt: DateTime.now(),
                    );
                    
                    await addFoodEntry(entry);
                    
                    // Invalidate meal entries provider to refresh meal detail screens
                    ref.invalidate(mealEntriesProvider(currentMealType));
                    
                    Navigator.pop(sheetContext);
                    EnhancedSnackBar.showSuccess(
                      context,
                      message: 'Added $name to ${currentMealType.displayName}',
                    );
                    context.pop();
                  },
                  child: const Text('Add to Meal Log'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoodItem {
  final String name;
  final int calories;
  final String serving;

  _FoodItem({
    required this.name,
    required this.calories,
    required this.serving,
  });
}
