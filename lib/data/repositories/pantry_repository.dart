import 'package:flutter/foundation.dart' show debugPrint;
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/data/models/pantry_model.dart';

class PantryRepository {

  // Get all pantry items for a user
  Future<List<PantryItem>> getPantryItems(String userId) async {
    if (userId.isEmpty) return [];

    try {
      final response = await SupabaseService.client
          .from('user_pantry')
          .select()
          .eq('user_id', userId)
          .order('ingredient_name');

      return (response as List)
          .map((json) => PantryItem.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching pantry items: $e');
      return [];
    }
  }

  // Get pantry item by ingredient name and unit
  // Uses case-insensitive matching for better flexibility
  Future<PantryItem?> getPantryItem(
    String userId,
    String ingredientName,
    String unit,
  ) async {
    if (userId.isEmpty) return null;

    try {
      // Normalize input (trim and lowercase for comparison)
      final normalizedName = ingredientName.trim().toLowerCase();
      final normalizedUnit = unit.trim().toLowerCase();

      // Get all pantry items for the user to do case-insensitive matching
      final response = await SupabaseService.client
          .from('user_pantry')
          .select()
          .eq('user_id', userId);

      if (response == null || (response as List).isEmpty) return null;

      // Find matching item with case-insensitive comparison
      for (final item in response) {
        final itemName = (item['ingredient_name'] as String? ?? '').toLowerCase().trim();
        final itemUnit = (item['unit'] as String? ?? '').toLowerCase().trim();
        
        if (itemName == normalizedName && itemUnit == normalizedUnit) {
          return PantryItem.fromJson(item as Map<String, dynamic>);
        }
      }

      return null;
    } catch (e) {
      debugPrint('Error fetching pantry item: $e');
      return null;
    }
  }

  // Add or update pantry item
  Future<PantryItem> upsertPantryItem(PantryItem item) async {
    try {
      final json = item.toJson();
      json.remove('id'); // Let database generate ID if new
      json['updated_at'] = DateTime.now().toIso8601String();

      final response = await SupabaseService.client
          .from('user_pantry')
          .upsert(json, onConflict: 'user_id,ingredient_name,unit')
          .select()
          .single();

      return PantryItem.fromJson(response);
    } catch (e) {
      print('Error upserting pantry item: $e');
      rethrow;
    }
  }

  // Delete pantry item
  Future<void> deletePantryItem(String itemId) async {
    try {
      await SupabaseService.client
          .from('user_pantry')
          .delete()
          .eq('id', itemId);
    } catch (e) {
      print('Error deleting pantry item: $e');
      rethrow;
    }
  }

  // Check if user has enough of an ingredient
  // Returns the pantry item if found, null otherwise
  Future<PantryItem?> _getPantryItemForCheck(
    String userId,
    String ingredientName,
    String unit,
  ) async {
    if (userId.isEmpty) return null;

    try {
      // Normalize input (trim and lowercase for comparison)
      final normalizedName = ingredientName.trim().toLowerCase();
      final normalizedUnit = unit.trim().toLowerCase();

      // Get all pantry items for the user to do case-insensitive matching
      final response = await SupabaseService.client
          .from('user_pantry')
          .select()
          .eq('user_id', userId);

      if (response == null || (response as List).isEmpty) return null;

      // Find matching item with case-insensitive comparison
      for (final item in response) {
        final itemName = (item['ingredient_name'] as String? ?? '').toLowerCase().trim();
        final itemUnit = (item['unit'] as String? ?? '').toLowerCase().trim();
        
        if (itemName == normalizedName && itemUnit == normalizedUnit) {
          return PantryItem.fromJson(item as Map<String, dynamic>);
        }
      }

      return null;
    } catch (e) {
      debugPrint('Error fetching pantry item: $e');
      return null;
    }
  }

  // Check if user has enough of an ingredient
  Future<bool> hasEnoughIngredient(
    String userId,
    String ingredientName,
    double requiredQuantity,
    String unit,
  ) async {
    final item = await _getPantryItemForCheck(userId, ingredientName, unit);
    if (item == null) return false;
    return item.quantity >= requiredQuantity;
  }

  // Deduct ingredient from pantry (use ingredient)
  Future<bool> deductIngredient(
    String userId,
    String ingredientName,
    double quantity,
    String unit,
  ) async {
    if (userId.isEmpty) return false;

    try {
      final item = await _getPantryItemForCheck(userId, ingredientName, unit);
      if (item == null) return false;

      final newQuantity = item.quantity - quantity;
      
      if (newQuantity <= 0) {
        // Remove item if quantity becomes 0 or negative
        await deletePantryItem(item.id);
      } else {
        // Update quantity
        final updatedItem = item.copyWith(
          quantity: newQuantity,
          updatedAt: DateTime.now(),
        );
        await upsertPantryItem(updatedItem);
      }
      
      return true;
    } catch (e) {
      debugPrint('Error deducting ingredient: $e');
      return false;
    }
  }
}

