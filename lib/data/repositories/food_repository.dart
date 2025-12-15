import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/data/models/food_model.dart';
import 'package:uuid/uuid.dart';

class FoodRepository {
  final _uuid = const Uuid();

  // Check if Supabase is available
  bool get _useSupabase => SupabaseService.isConfigured;

  // Get all food entries for a user on a specific date
  Future<List<FoodEntry>> getFoodEntriesForDate(String userId, DateTime date) async {
    // Return empty list if no user is logged in
    if (userId.isEmpty) {
      return [];
    }

    if (!_useSupabase) {
      return [];
    }

    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final response = await SupabaseService.client
          .from('food_entries')
          .select()
          .eq('user_id', userId)
          .gte('logged_at', startOfDay.toIso8601String())
          .lt('logged_at', endOfDay.toIso8601String())
          .order('logged_at', ascending: true);

      return (response as List)
          .map((map) => FoodEntry.fromJson(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      print('Error fetching food entries: $e');
      return [];
    }
  }

  // Get all food entries for a date range (optimized for weekly reports)
  Future<List<FoodEntry>> getFoodEntriesForDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    if (userId.isEmpty || !_useSupabase) {
      return [];
    }

    try {
      final startOfRange = DateTime(startDate.year, startDate.month, startDate.day);
      final endOfRange = DateTime(endDate.year, endDate.month, endDate.day).add(const Duration(days: 1));

      final response = await SupabaseService.client
          .from('food_entries')
          .select()
          .eq('user_id', userId)
          .gte('logged_at', startOfRange.toIso8601String())
          .lt('logged_at', endOfRange.toIso8601String())
          .order('logged_at', ascending: true);

      return (response as List)
          .map((map) => FoodEntry.fromJson(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      print('Error fetching food entries for date range: $e');
      return [];
    }
  }

  // Get food entries by meal type
  Future<List<FoodEntry>> getFoodEntriesByMealType(
    String userId, 
    DateTime date, 
    MealType mealType,
  ) async {
    final entries = await getFoodEntriesForDate(userId, date);
    return entries.where((e) => e.mealType == mealType).toList();
  }

  // Add a new food entry
  Future<FoodEntry> addFoodEntry(FoodEntry entry) async {
    // Validate userId
    if (entry.userId.isEmpty) {
      throw Exception('User ID is required to add food entry');
    }

    final newEntry = entry.copyWith(
      id: entry.id.isEmpty ? _uuid.v4() : entry.id,
      createdAt: DateTime.now(),
    );

    if (!_useSupabase) {
      return newEntry;
    }

    try {
      final json = newEntry.toJson();
      // Convert empty string food_id to null
      if (json['food_id'] == '') {
        json['food_id'] = null;
      }
      
      await SupabaseService.client
          .from('food_entries')
          .insert(json);
      return newEntry;
    } catch (e) {
      print('Error adding food entry: $e');
      rethrow;
    }
  }

  // Update a food entry
  Future<void> updateFoodEntry(FoodEntry entry) async {
    if (!_useSupabase) return;

    try {
      await SupabaseService.client
          .from('food_entries')
          .update(entry.toJson())
          .eq('id', entry.id);
    } catch (e) {
      print('Error updating food entry: $e');
    }
  }

  // Delete a food entry
  Future<void> deleteFoodEntry(String id) async {
    if (!_useSupabase) return;

    try {
      await SupabaseService.client
          .from('food_entries')
          .delete()
          .eq('id', id);
    } catch (e) {
      print('Error deleting food entry: $e');
    }
  }

  // Search foods in database
  Future<List<Food>> searchFoods(String query, {int limit = 20}) async {
    if (!_useSupabase) {
      return [];
    }

    try {
      final response = await SupabaseService.client
          .from('foods')
          .select()
          .ilike('name', '%$query%')
          .limit(limit);

      return (response as List)
          .map((map) => Food.fromJson(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      print('Error searching foods: $e');
      return [];
    }
  }

  // Get food by barcode
  Future<Food?> getFoodByBarcode(String barcode) async {
    if (!_useSupabase) return null;

    try {
      final response = await SupabaseService.client
          .from('foods')
          .select()
          .eq('barcode', barcode)
          .maybeSingle();

      if (response == null) return null;
      return Food.fromJson(Map<String, dynamic>.from(response));
    } catch (e) {
      print('Error fetching food by barcode: $e');
      return null;
    }
  }

  // Get food by ID
  Future<Food?> getFoodById(String id) async {
    if (!_useSupabase) {
      return null;
    }

    try {
      final response = await SupabaseService.client
          .from('foods')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return Food.fromJson(Map<String, dynamic>.from(response));
    } catch (e) {
      print('Error fetching food by id: $e');
      return null;
    }
  }

  // Add a new food to database
  Future<Food> addFood(Food food) async {
    final newFood = food.copyWith(
      id: food.id.isEmpty ? _uuid.v4() : food.id,
      createdAt: DateTime.now(),
    );

    if (!_useSupabase) return newFood;

    try {
      await SupabaseService.client
          .from('foods')
          .insert(newFood.toJson());
      return newFood;
    } catch (e) {
      print('Error adding food: $e');
      return newFood;
    }
  }

}
