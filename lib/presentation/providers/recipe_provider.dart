import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mealmate/data/models/recipe_model.dart';
import 'package:mealmate/data/repositories/recipe_repository.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';

// Recipe repository provider
final recipeRepositoryProvider = Provider((ref) => RecipeRepository());

// Selected category for filtering
final selectedCategoryProvider = StateProvider<RecipeCategory?>((ref) => null);

// Search query provider
final recipeSearchQueryProvider = StateProvider<String>((ref) => '');

// Recipes list provider
// Using keepAlive to cache recipes and improve performance
final recipesProvider = FutureProvider.autoDispose<List<Recipe>>((ref) async {
  final recipeRepo = ref.watch(recipeRepositoryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final searchQuery = ref.watch(recipeSearchQueryProvider);

  // Keep provider alive to cache data
  ref.keepAlive();

  return recipeRepo.getRecipes(
    category: category,
    searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
  );
});

// Single recipe detail provider
final recipeDetailProvider = FutureProvider.autoDispose.family<Recipe?, String>((ref, recipeId) async {
  final recipeRepo = ref.watch(recipeRepositoryProvider);
  return recipeRepo.getRecipeById(recipeId);
});

// Favorite recipe IDs provider
final favoriteRecipeIdsProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final recipeRepo = ref.watch(recipeRepositoryProvider);
  return recipeRepo.getUserFavoriteIds(userId);
});

// Toggle favorite provider
final toggleFavoriteProvider = Provider((ref) {
  final userId = ref.watch(currentUserIdProvider);
  final recipeRepo = ref.watch(recipeRepositoryProvider);
  
  return (String recipeId, bool isFavorite) async {
    await recipeRepo.toggleFavorite(recipeId, userId, isFavorite);
    ref.invalidate(favoriteRecipeIdsProvider);
    ref.invalidate(recipeDetailProvider(recipeId));
    ref.invalidate(recipesProvider);
  };
});

// Recipe categories
final recipeCategoriesProvider = Provider<List<RecipeCategory>>((ref) {
  return RecipeCategory.values;
});
