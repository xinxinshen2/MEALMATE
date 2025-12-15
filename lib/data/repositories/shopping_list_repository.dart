import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/data/models/pantry_model.dart';
import 'package:uuid/uuid.dart';

class ShoppingListRepository {
  final _uuid = const Uuid();

  // Get all shopping list items for a user
  Future<List<ShoppingListItem>> getShoppingListItems(
    String userId, {
    bool? includeCompleted,
  }) async {
    if (userId.isEmpty) return [];

    try {
      var query = SupabaseService.client
          .from('shopping_list')
          .select()
          .eq('user_id', userId);

      if (includeCompleted != null) {
        query = query.eq('is_completed', includeCompleted);
      }

      final response = await query.order('priority', ascending: false).order('created_at');

      return (response as List)
          .map((json) => ShoppingListItem.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching shopping list items: $e');
      return [];
    }
  }

  // Add item to shopping list
  Future<ShoppingListItem> addShoppingListItem(ShoppingListItem item) async {
    try {
      final json = item.toJson();
      json.remove('id'); // Let database generate ID

      final response = await SupabaseService.client
          .from('shopping_list')
          .insert(json)
          .select()
          .single();

      return ShoppingListItem.fromJson(response);
    } catch (e) {
      print('Error adding shopping list item: $e');
      rethrow;
    }
  }

  // Update shopping list item
  Future<ShoppingListItem> updateShoppingListItem(ShoppingListItem item) async {
    try {
      final json = item.toJson();
      json.remove('created_at'); // Don't update created_at

      final response = await SupabaseService.client
          .from('shopping_list')
          .update(json)
          .eq('id', item.id)
          .select()
          .single();

      return ShoppingListItem.fromJson(response);
    } catch (e) {
      print('Error updating shopping list item: $e');
      rethrow;
    }
  }

  // Toggle item completion
  Future<ShoppingListItem> toggleItemCompletion(String itemId, bool isCompleted) async {
    try {
      final updateData = {
        'is_completed': isCompleted,
        if (isCompleted) 'completed_at': DateTime.now().toIso8601String(),
        if (!isCompleted) 'completed_at': null,
      };

      final response = await SupabaseService.client
          .from('shopping_list')
          .update(updateData)
          .eq('id', itemId)
          .select()
          .single();

      return ShoppingListItem.fromJson(response);
    } catch (e) {
      print('Error toggling shopping list item: $e');
      rethrow;
    }
  }

  // Delete shopping list item
  Future<void> deleteShoppingListItem(String itemId) async {
    try {
      await SupabaseService.client
          .from('shopping_list')
          .delete()
          .eq('id', itemId);
    } catch (e) {
      print('Error deleting shopping list item: $e');
      rethrow;
    }
  }

  // Add multiple items from a recipe (missing ingredients)
  Future<List<ShoppingListItem>> addMissingIngredients(
    String userId,
    String recipeId,
    List<Map<String, dynamic>> missingIngredients,
  ) async {
    final items = <ShoppingListItem>[];

    for (final ingredient in missingIngredients) {
      final item = ShoppingListItem(
        id: _uuid.v4(),
        userId: userId,
        ingredientName: ingredient['name'] as String,
        quantity: (ingredient['quantity'] as num).toDouble(),
        unit: ingredient['unit'] as String,
        recipeId: recipeId,
        priority: ingredient['priority'] as int? ?? 0,
        createdAt: DateTime.now(),
      );

      try {
        final added = await addShoppingListItem(item);
        items.add(added);
      } catch (e) {
        print('Error adding shopping list item: $e');
      }
    }

    return items;
  }

  // Clear completed items
  Future<void> clearCompletedItems(String userId) async {
    try {
      await SupabaseService.client
          .from('shopping_list')
          .delete()
          .eq('user_id', userId)
          .eq('is_completed', true);
    } catch (e) {
      print('Error clearing completed items: $e');
      rethrow;
    }
  }
}

