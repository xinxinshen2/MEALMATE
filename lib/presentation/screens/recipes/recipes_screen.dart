import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/core/utils/debouncer.dart';
import 'package:mealmate/data/models/recipe_model.dart';
import 'package:mealmate/presentation/providers/recipe_provider.dart';
import 'package:mealmate/presentation/widgets/recipe_card.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';

class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  final _searchController = TextEditingController();
  late final Debouncer _debouncer;

  @override
  void initState() {
    super.initState();
    _searchController.clear();
    Future.microtask(() {
      ref.invalidate(recipesProvider);
      ref.read(recipeSearchQueryProvider.notifier).state = '';
    });
    _debouncer = Debouncer(delay: const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipesAsync = ref.watch(recipesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: null,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const BouncingScrollPhysics(),
          children: [
            // 1. Discover Title + Icons
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                12,
                AppSpacing.pageHorizontal,
                0,
              ),
              child: _buildHeaderSection(context, ref, isDark),
            ),

            // 2. Search bar + spacing
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
              ),
              child: _buildSearchBar(context, isDark),
            ),
            const SizedBox(height: 12),

            // 3. Category chips
            _buildCategoryFilterRow(context, ref, isDark, selectedCategory),
            const SizedBox(height: 12),

            // 4. Recipes Content
            recipesAsync.when(
              data: (recipes) {
                if (recipes.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: _buildEmptyState(context, isDark),
                  );
                }

                // Featured recipe
                final featured = recipes.first;
                final otherRecipes = recipes.skip(1).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Featured Card
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal,
                      ),
                      child: _buildFeaturedCard(context, featured, isDark),
                    ),

                    // All Recipes title
                    if (otherRecipes.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageHorizontal,
                        ),
                        child: Text(
                          'All Recipes',
                          style: AppTypography.title2.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: isDark 
                                ? AppColors.darkTextPrimary 
                                : const Color(0xFF2A2A2A),
                          ),
                        ),
                      ),

                      // Recipes Grid
                      const SizedBox(height: 16),
                      _buildRecipeGrid(context, otherRecipes, isDark),
                    ],

                    const SizedBox(height: 80),
                  ],
                );
              },
              loading: () => Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal,
                  ),
                  child: SkeletonList(itemCount: 6),
                ),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Failed to load recipes',
                        style: AppTypography.headline.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: isDark 
                              ? AppColors.darkTextPrimary 
                              : const Color(0xFF2A2A2A),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () => ref.refresh(recipesProvider),
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, WidgetRef ref, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            'Discover',
            style: AppTypography.largeTitle.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: isDark 
                  ? AppColors.darkTextPrimary 
                  : const Color(0xFF2A2A2A),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            right: AppSpacing.sm,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
            onPressed: () {
              HapticFeedback.lightImpact();
              context.push('/recipes/create');
            },
            icon: Icon(
              Icons.add_circle_outline,
              color: isDark 
                  ? AppColors.darkTextPrimary 
                  : const Color(0xFF3E8A60),
              size: 24,
            ),
            tooltip: 'Create Recipe',
          ),
        ),
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          visualDensity: VisualDensity.compact,
          onPressed: () {
            HapticFeedback.lightImpact();
            _showFavoritesSheet(context, ref, isDark);
          },
          icon: Icon(
            Icons.favorite_border,
            color: isDark 
                ? AppColors.darkTextPrimary 
                : const Color(0xFF3E8A60),
            size: 24,
          ),
          tooltip: 'Favorites',
        ),
      ],
    );
  }

  Widget _buildCategoryFilterRow(BuildContext context, WidgetRef ref, bool isDark, RecipeCategory? selectedCategory) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageHorizontal,
        ),
        children: [
          _buildCategoryChip(
            context,
            label: 'All',
            isSelected: selectedCategory == null,
            onTap: () {
              HapticFeedback.selectionClick();
              ref.read(selectedCategoryProvider.notifier).state = null;
            },
          ),
          ...RecipeCategory.values.map((category) => Padding(
            padding: const EdgeInsets.only(left: AppSpacing.sm),
            child: _buildCategoryChip(
              context,
              label: category.displayName,
              emoji: category.emoji,
              isSelected: selectedCategory == category,
              onTap: () {
                HapticFeedback.selectionClick();
                ref.read(selectedCategoryProvider.notifier).state = category;
              },
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkInputBackground : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: isDark ? null : Border.all(
          color: const Color(0xFFE8E8E8),
          width: 1,
        ),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: AppTypography.body.copyWith(
          fontSize: 14,
          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF2A2A2A),
        ),
        decoration: InputDecoration(
          hintText: 'Search recipes...',
          hintStyle: AppTypography.body.copyWith(
            fontSize: 14,
            color: isDark ? AppColors.darkTextTertiary : const Color(0xFF7A7A7A),
          ),
          prefixIcon: Icon(
            Icons.search_outlined,
            color: isDark ? AppColors.darkTextTertiary : const Color(0xFF7A7A7A),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
        onChanged: (value) {
          _debouncer(() {
            ref.read(recipeSearchQueryProvider.notifier).state = value;
          });
        },
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context, {
    required String label,
    String? emoji,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    IconData? icon;

    if (label == 'Breakfast') {
      icon = Icons.wb_sunny_outlined;
    } else if (label == 'Lunch') {
      icon = Icons.restaurant_outlined;
    } else if (label == 'Dinner') {
      icon = Icons.nightlight_outlined;
    } else if (label == 'Snacks') {
      icon = Icons.lunch_dining_outlined;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 36,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected 
              ? const Color(0xFF3E8A60).withOpacity(0.15)
              : (isDark ? AppColors.darkSurface : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? const Color(0xFF3E8A60)
                : (isDark ? AppColors.darkDivider : const Color(0xFFE6E6E6)),
            width: 1,
          ),
          boxShadow: isDark ? null : [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected 
                    ? const Color(0xFF3E8A60)
                    : (isDark 
                        ? AppColors.darkTextSecondary 
                        : Colors.black.withOpacity(0.65)),
              ),
              const SizedBox(width: 10),
            ],
            Text(
              label,
              style: AppTypography.subhead.copyWith(
                fontSize: 12,
                color: isSelected 
                    ? const Color(0xFF3E8A60)
                    : (isDark 
                        ? AppColors.darkTextPrimary 
                        : Colors.black.withOpacity(0.65)),
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(BuildContext context, Recipe recipe, bool isDark) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/recipes/${recipe.id}');
      },
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark ? AppColors.darkSurface : Colors.white,
          boxShadow: isDark ? null : [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              if (recipe.imageUrl != null)
                Positioned.fill(
                  child: Image.network(
                    recipe.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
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
                )
              else
                Container(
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
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.25),
                      Colors.black.withAlpha(179),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Featured badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3E8A60).withOpacity(0.22),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Featured',
                        style: AppTypography.caption2.copyWith(
                          fontSize: 12,
                          color: const Color(0xFF3E8A60),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      recipe.name,
                      style: AppTypography.title2.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.23),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Transform.translate(
                          offset: const Offset(0, -1.5),
                          child: Icon(
                            Icons.whatshot_outlined,
                            size: 14,
                            color: Colors.white.withOpacity(0.87),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${recipe.caloriesPerServing} kcal',
                          style: AppTypography.subhead.copyWith(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.87),
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.23),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Transform.translate(
                          offset: const Offset(0, -1.5),
                          child: Icon(
                            Icons.schedule_outlined,
                            size: 14,
                            color: Colors.white.withOpacity(0.87),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${recipe.totalTimeMin} min',
                          style: AppTypography.subhead.copyWith(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.87),
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.23),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Transform.translate(
                          offset: const Offset(0, -1.5),
                          child: Icon(
                            Icons.restaurant_outlined,
                            size: 14,
                            color: Colors.white.withOpacity(0.87),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          recipe.difficulty.displayName,
                          style: AppTypography.subhead.copyWith(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.87),
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.23),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeGrid(BuildContext context, List<Recipe> recipes, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
      ),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
        children: recipes.map((recipe) {
          return RecipeCard(
            recipe: recipe,
            onTap: () {
              HapticFeedback.lightImpact();
              context.push('/recipes/${recipe.id}');
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant_menu_rounded,
            size: 64,
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No recipes found',
            style: AppTypography.headline.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Try adjusting your search or filters',
            style: AppTypography.subhead.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showFavoritesSheet(BuildContext context, WidgetRef ref, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (sheetContext, scrollController) => Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: AppSpacing.sm),
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkDivider : AppColors.separator,
                  borderRadius: AppSpacing.borderRadiusFull,
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Icon(
                      Icons.favorite_outlined,
                      color: const Color(0xFF3E8A60),
                      size: 24,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Favorites',
                      style: AppTypography.title2.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: isDark 
                            ? AppColors.darkTextPrimary 
                            : const Color(0xFF2A2A2A),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Content - Use Consumer to reactively watch recipes
              Expanded(
                child: Consumer(
                  builder: (context, watchRef, child) {
                    final recipesAsync = watchRef.watch(recipesProvider);
                    return recipesAsync.when(
                      data: (recipes) {
                        final favorites = recipes.where((r) => r.isFavorite).toList();
                        if (favorites.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.favorite_border,
                                  size: 64,
                                  color: isDark 
                                      ? AppColors.darkTextTertiary 
                                      : const Color(0xFF7A7A7A),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'No favorites yet',
                                  style: AppTypography.headline.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: isDark 
                                        ? AppColors.darkTextPrimary 
                                        : const Color(0xFF2A2A2A),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Tap the heart on recipes to add them here',
                                  style: AppTypography.subhead.copyWith(
                                    fontSize: 14,
                                    color: isDark 
                                        ? AppColors.darkTextSecondary 
                                        : const Color(0xFF5A5A5A),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: favorites.length,
                          itemBuilder: (context, index) {
                            final recipe = favorites[index];
                            return ListTile(
                              leading: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  borderRadius: AppSpacing.borderRadiusSm,
                                  color: AppColors.primary.withAlpha(26),
                                  image: recipe.imageUrl != null
                                      ? DecorationImage(
                                          image: NetworkImage(recipe.imageUrl!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: recipe.imageUrl == null
                                    ? const Icon(
                                        Icons.restaurant_outlined,
                                        color: Color(0xFF3E8A60),
                                      )
                                    : null,
                              ),
                              title: Text(
                                recipe.name,
                                style: AppTypography.headline.copyWith(
                                  fontSize: 14,
                                  color: isDark 
                                      ? AppColors.darkTextPrimary 
                                      : const Color(0xFF2A2A2A),
                                ),
                              ),
                              subtitle: Text(
                                '${recipe.caloriesPerServing} kcal • ${recipe.totalTimeMin} min',
                                style: AppTypography.caption1.copyWith(
                                  fontSize: 12,
                                  color: isDark 
                                      ? AppColors.darkTextSecondary 
                                      : const Color(0xFF5A5A5A),
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right_outlined,
                                color: isDark 
                                    ? AppColors.darkTextTertiary 
                                    : const Color(0xFF7A7A7A),
                              ),
                              onTap: () {
                                Navigator.pop(sheetContext);
                                context.push('/recipes/${recipe.id}');
                              },
                            );
                          },
                        );
                      },
                      loading: () => Center(
                        child: SkeletonList(itemCount: 3, isHorizontal: true),
                      ),
                      error: (_, __) => Center(
                        child: Text(
                          'Failed to load favorites',
                          style: AppTypography.body.copyWith(
                            color: isDark 
                                ? AppColors.darkTextSecondary 
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}