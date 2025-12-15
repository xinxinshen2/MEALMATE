import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/data/models/recipe_model.dart';
import 'package:uuid/uuid.dart';

class RecipeRepository {
  final _uuid = const Uuid();

  // Get current user ID
  String? get _currentUserId => SupabaseService.currentUser?.id;

  // Get all recipes from Supabase
  Future<List<Recipe>> getRecipes({
    RecipeCategory? category,
    String? searchQuery,
    int limit = 50,
  }) async {
    try {
      // Get favorite IDs for current user
      final favoriteIds = await getUserFavoriteIds(_currentUserId ?? '');
      
      var query = SupabaseService.client
          .from('recipes')
          .select('*, recipe_ingredients(*), recipe_steps(*), recipe_tags(*)');

      if (category != null) {
        query = query.eq('category', category.name);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('name', '%$searchQuery%');
      }

      final response = await query.limit(limit);

      return (response as List).map((map) {
        final recipeMap = Map<String, dynamic>.from(map);
        // Transform nested data
        recipeMap['ingredients'] = recipeMap['recipe_ingredients'] ?? [];
        recipeMap['steps'] = recipeMap['recipe_steps'] ?? [];
        recipeMap['tags'] = (recipeMap['recipe_tags'] as List?)
                ?.map((tag) => tag['tag'] as String)
                .toList() ??
            [];
        
        final recipe = Recipe.fromJson(recipeMap);
        return recipe.copyWith(isFavorite: favoriteIds.contains(recipe.id));
      }).toList();
    } catch (e) {
      print('Error fetching recipes: $e');
      return [];
    }
  }

  // Get recipe by ID from Supabase
  Future<Recipe?> getRecipeById(String id) async {
    try {
      // Get favorite IDs for current user
      final favoriteIds = await getUserFavoriteIds(_currentUserId ?? '');
      
      final response = await SupabaseService.client
          .from('recipes')
          .select('*, recipe_ingredients(*), recipe_steps(*), recipe_tags(*)')
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      
      final recipeMap = Map<String, dynamic>.from(response);
      // Transform nested data
      recipeMap['ingredients'] = recipeMap['recipe_ingredients'] ?? [];
      recipeMap['steps'] = recipeMap['recipe_steps'] ?? [];
      recipeMap['tags'] = (recipeMap['recipe_tags'] as List?)
              ?.map((tag) => tag['tag'] as String)
              .toList() ??
          [];
      
      final recipe = Recipe.fromJson(recipeMap);
      return recipe.copyWith(isFavorite: favoriteIds.contains(recipe.id));
    } catch (e) {
      print('Error fetching recipe: $e');
      return null;
    }
  }

  // Toggle favorite in Supabase
  Future<void> toggleFavorite(String recipeId, String userId, bool isFavorite) async {
    if (userId.isEmpty) {
      print('User not logged in, cannot toggle favorite');
      return;
    }

    try {
      if (isFavorite) {
        // Remove from favorites
        await SupabaseService.client
            .from('user_favorites')
            .delete()
            .eq('user_id', userId)
            .eq('recipe_id', recipeId);
      } else {
        // Add to favorites
        await SupabaseService.client
            .from('user_favorites')
            .insert({
              'id': _uuid.v4(),
              'user_id': userId,
              'recipe_id': recipeId,
              'created_at': DateTime.now().toIso8601String(),
            });
      }
    } catch (e) {
      print('Error toggling favorite: $e');
      rethrow;
    }
  }

  // Get user favorites from Supabase
  Future<List<String>> getUserFavoriteIds(String userId) async {
    if (userId.isEmpty) return [];

    try {
      final response = await SupabaseService.client
          .from('user_favorites')
          .select('recipe_id')
          .eq('user_id', userId);

      return (response as List)
          .map((map) => map['recipe_id'] as String)
          .toList();
    } catch (e) {
      print('Error fetching favorites: $e');
      return [];
    }
  }

  // Create a new recipe
  Future<Recipe> createRecipe(Recipe recipe) async {
    final userId = _currentUserId;
    if (userId == null || userId.isEmpty) {
      throw Exception('User must be logged in to create recipes');
    }

    try {
      final recipeId = _uuid.v4();
    final now = DateTime.now();
    
      // Insert recipe (remove nested fields that go to separate tables)
      final recipeJson = recipe.toJson();
      recipeJson['id'] = recipeId;
      recipeJson['created_by'] = userId;
      recipeJson['created_at'] = now.toIso8601String();
      recipeJson['updated_at'] = now.toIso8601String();
      
      // Remove fields that are stored in separate tables
      recipeJson.remove('ingredients');
      recipeJson.remove('steps');
      recipeJson.remove('tags');

      await SupabaseService.client
          .from('recipes')
          .insert(recipeJson);

      // Insert ingredients
      if (recipe.ingredients.isNotEmpty) {
        final ingredientsJson = recipe.ingredients.asMap().entries.map((entry) {
          final index = entry.key;
          final ingredient = entry.value;
          return {
            'id': _uuid.v4(),
            'recipe_id': recipeId,
            'food_id': ingredient.foodId,
            'ingredient_name': ingredient.ingredientName,
            'quantity': ingredient.quantity,
            'unit': ingredient.unit,
            'notes': ingredient.notes,
            'order_index': index,
          };
        }).toList();

        await SupabaseService.client
            .from('recipe_ingredients')
            .insert(ingredientsJson);
      }

      // Insert steps
      if (recipe.steps.isNotEmpty) {
        final stepsJson = recipe.steps.map((step) {
          return {
            'id': _uuid.v4(),
            'recipe_id': recipeId,
            'step_number': step.stepNumber,
            'instruction': step.instruction,
            'duration_min': step.durationMin,
            'image_url': step.imageUrl,
          };
        }).toList();

        await SupabaseService.client
            .from('recipe_steps')
            .insert(stepsJson);
      }

      // Insert tags
      if (recipe.tags.isNotEmpty) {
        final tagsJson = recipe.tags.map((tag) {
          return {
            'id': _uuid.v4(),
            'recipe_id': recipeId,
            'tag': tag,
          };
        }).toList();

        await SupabaseService.client
            .from('recipe_tags')
            .insert(tagsJson);
      }

      // Fetch and return the created recipe
      final createdRecipe = await getRecipeById(recipeId);
      if (createdRecipe == null) {
        throw Exception('Failed to retrieve created recipe');
      }
      return createdRecipe;
    } catch (e) {
      print('Error creating recipe: $e');
      rethrow;
    }
  }
}
